import 'package:cloud_firestore/cloud_firestore.dart' show SetOptions;
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/features/community/notification/data/repositories/community_notification_repository_impl.dart';

void main() {
  late FakeFirebaseFirestore firestore;
  late CommunityNotificationRepositoryImpl repository;

  const userId = 'user_1';

  setUp(() {
    firestore = FakeFirebaseFirestore();
    repository = CommunityNotificationRepositoryImpl(firestore: firestore);
  });

  Future<void> seedNotifications(int count, {bool isRead = false}) async {
    final collection =
        firestore.collection('users').doc(userId).collection('notifications');
    for (var i = 0; i < count; i++) {
      await collection.doc('n_$i').set({
        'type': 'comment',
        'isRead': isRead,
        'createdAt': DateTime(2026, 1, 1).add(Duration(seconds: i)),
      });
    }
    await firestore
        .collection('users')
        .doc(userId)
        .set({'unreadNotificationCount': isRead ? 0 : count});
  }

  Future<List<bool>> readFlags() async {
    final snapshot = await firestore
        .collection('users')
        .doc(userId)
        .collection('notifications')
        .get();
    return snapshot.docs
        .map((d) => d.data()['isRead'] as bool? ?? false)
        .toList();
  }

  Future<int?> unreadCount() async {
    final doc = await firestore.collection('users').doc(userId).get();
    return (doc.data()?['unreadNotificationCount'] as num?)?.toInt();
  }

  // 안 읽은 수(unreadNotificationCount)는 트랜잭션 안에서
  // FieldValue.increment(-1)로 고친다. fake_cloud_firestore는 트랜잭션의
  // set(merge)에서 increment를 기존 값에 적용하지 않고 늘 0 기준으로
  // 계산한다. 그래서 트랜잭션을 쓰는 경로에서는 카운터를 확인하지 않는다.
  // 배치로 0을 그대로 써 넣는 경로(markAllAsRead, deleteAllNotifications)는
  // 확인할 수 있다.

  group('markAsRead', () {
    test('읽지 않은 알림을 읽음으로 바꾼다', () async {
      await seedNotifications(3);

      await repository.markAsRead(userId: userId, notificationId: 'n_1');

      final doc = await firestore
          .collection('users')
          .doc(userId)
          .collection('notifications')
          .doc('n_1')
          .get();
      expect(doc.data()!['isRead'], true);
      expect(doc.data()!['readAt'], isNotNull);
    });

    test('없는 알림을 읽음 처리해도 던지지 않는다', () async {
      await seedNotifications(1);

      await repository.markAsRead(userId: userId, notificationId: '없는id');

      expect(await readFlags(), [false]);
    });
  });

  group('markAllAsRead', () {
    test('500개를 넘겨도 전부 읽음으로 바꾼다', () async {
      // Firestore WriteBatch는 한 번에 500개까지다. 전에는 한 배치에
      // 통째로 담아서, 이만큼 쌓인 사용자는 "전체 읽음"을 영영 못 했다.
      await seedNotifications(501);

      await repository.markAllAsRead(userId);

      final flags = await readFlags();
      expect(flags, hasLength(501));
      expect(flags.every((read) => read), isTrue);
      expect(await unreadCount(), 0);
    });

    test('안 읽은 것이 없으면 아무것도 하지 않는다', () async {
      await seedNotifications(2, isRead: true);
      await firestore
          .collection('users')
          .doc(userId)
          .set({'unreadNotificationCount': 7});

      await repository.markAllAsRead(userId);

      // 손대지 않으므로 카운터도 그대로다.
      expect(await unreadCount(), 7);
    });
  });

  group('deleteAllNotifications', () {
    test('500개를 넘겨도 전부 지우고 안 읽은 수를 0으로 만든다', () async {
      await seedNotifications(1001);

      await repository.deleteAllNotifications(userId);

      expect(await readFlags(), isEmpty);
      expect(await unreadCount(), 0);
    });
  });

  group('deleteNotification', () {
    test('지정한 알림만 지운다', () async {
      await seedNotifications(3);

      await repository.deleteNotification(
          userId: userId, notificationId: 'n_0');

      final snapshot = await firestore
          .collection('users')
          .doc(userId)
          .collection('notifications')
          .get();
      expect(snapshot.docs.map((d) => d.id), ['n_1', 'n_2']);
    });

    // 안 읽은 알림을 지울 때만 안 읽은 수를 줄인다(정리 잡 반복 770, 부정 빼기).
    // 거꾸로면 지운 알림의 빨간 점 수가 남고, 읽은 것을 지우면 수가 줄어든다.
    // 가짜 Firestore는 트랜잭션의 increment를 0 기준으로 세므로(위 설명)
    // 값 대신 '건드렸는지'만 본다.
    test('안 읽은 알림을 지우면 안 읽은 수를 고친다', () async {
      await seedNotifications(3);

      await repository.deleteNotification(
          userId: userId, notificationId: 'n_0');

      expect(await unreadCount(), isNot(3));
    });

    test('읽은 알림을 지우면 안 읽은 수는 그대로다', () async {
      await seedNotifications(3, isRead: true);

      await repository.deleteNotification(
          userId: userId, notificationId: 'n_0');

      expect(await unreadCount(), 0);
    });
  });

  // 다른 칸은 그대로 둔다(정리 잡 반복 933). 알림 문서와 사용자 문서에 쓰는 여섯 곳이 다
  // `SetOptions(merge: true)`인데, `merge: false`로 바꿔도 모든 테스트가 통과했다 - 빠지면
  // **전체 읽음·전체 지우기 때 사용자 문서(패롯·닉네임 등)가 통째로 지워지고**, 읽음
  // 처리한 알림은 종류·내용 칸을 잃는다.
  // 하나 읽음·하나 지우기(트랜잭션)는 여기서 못 묶는다: fake_cloud_firestore 4.4.0의
  // `Transaction.set`은 옵션을 버리고 늘 덮어써서 고치기 전 코드에서도 다른 칸이 사라진다.
  group('쓸 때 다른 칸을 지우지 않는다', () {
    Future<Map<String, dynamic>> userDoc() async =>
        (await firestore.collection('users').doc(userId).get()).data() ?? {};

    Future<Map<String, dynamic>> notificationDoc(String id) async =>
        (await firestore
                    .collection('users')
                    .doc(userId)
                    .collection('notifications')
                    .doc(id)
                    .get())
                .data() ??
            {};

    setUp(() async {
      await seedNotifications(2);
      await firestore
          .collection('users')
          .doc(userId)
          .set({'nickname': '앵무', 'credits': 30}, SetOptions(merge: true));
    });

    void expectUserKept(Map<String, dynamic> user) {
      expect(user['nickname'], '앵무');
      expect(user['credits'], 30);
    }

    test('전체 읽음', () async {
      await repository.markAllAsRead(userId);
      expectUserKept(await userDoc());
      expect((await notificationDoc('n_1'))['type'], 'comment');
    });

    test('전체 지우기', () async {
      await repository.deleteAllNotifications(userId);
      expectUserKept(await userDoc());
    });
  });

  // 안 읽은 수를 하나 줄인다(정리 잡 반복 936). 트랜잭션 두 곳의 `increment(-1)`을
  // `increment(0)`으로 바꿔도 통과했다 - 줄지 않으면 **읽거나 지운 뒤에도 뱃지 숫자가
  // 그대로 남는다.** 위 주석대로 이 fake는 트랜잭션 쓰기에서 기존 값을 버리고 0에서
  // 센다. 그래서 **카운터를 0에서 시작하게 두면** fake와 실제 Firestore가 같은 값(-1)을
  // 낸다 - 줄였는지(0이 아닌지)만 그 자리에서 볼 수 있다.
  group('트랜잭션에서 안 읽은 수를 하나 줄인다', () {
    setUp(() async {
      await seedNotifications(1);
      await firestore
          .collection('users')
          .doc(userId)
          .set({'unreadNotificationCount': 0});
    });

    test('하나 읽음', () async {
      await repository.markAsRead(userId: userId, notificationId: 'n_0');
      expect(await unreadCount(), -1);
    });

    test('안 읽은 알림 하나 지우기', () async {
      await repository.deleteNotification(userId: userId, notificationId: 'n_0');
      expect(await unreadCount(), -1);
    });
  });
}
