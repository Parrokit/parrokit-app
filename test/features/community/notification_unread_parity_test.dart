// 안 읽은 알림을 가리는 이름이 서버·앱·규칙에서 같다(정리 잡 반복 141).
//
// 알림 문서는 **서버가 만든다**(`functions/src/communityNotifications.ts`).
// 앱은 그것을 읽고, 읽음으로 바꾸고, 지운다. 그래서 컬렉션 이름과 `isRead`
// 칸 이름이 양쪽에서 같아야 하는데, 넷 중 어느 자리가 어긋나도 **조용하다.**
//
// - 뱃지 숫자를 다시 세는 쪽은 `where(isRead, false)`로 **조회**한다.
//   Firestore의 `where`는 그 칸이 없는 문서를 안 돌려주므로, 이름이 어긋나면
//   세어 본 값이 늘 0이 되고 **종이 안 울린다**
// - 읽는 쪽은 칸이 없으면 `false`로 본다 — 이름이 어긋나면 **읽은 알림도
//   영영 안 읽은 것처럼** 남는다
//
// 반복 138~140의 컬렉션 이름과 같은 꼴인데, 여기는 **맞은편이 서버**다.
import 'dart:io';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/features/community/notification/data/models/community_notification_model.dart';
import 'package:parrokit/features/community/notification/data/repositories/community_notification_repository_impl.dart';
import 'package:parrokit/features/community/shell/data/community_collections.dart';

void main() {
  String read(String path) => File(path)
      .readAsLinesSync()
      .where((line) => !line.trimLeft().startsWith('//'))
      .join('\n');

  group('서버가 만든 알림을 앱이 읽는다', () {
    late FakeFirebaseFirestore firestore;
    late CommunityNotificationRepositoryImpl repository;

    const userId = 'u1';

    setUp(() {
      firestore = FakeFirebaseFirestore();
      repository = CommunityNotificationRepositoryImpl(firestore: firestore);
    });

    /// 서버가 쓰는 대로 손으로 적는다(이 자리는 공용 값을 쓰면 안 된다 —
    /// 이름이 바뀌어도 함께 바뀌어서 어긋남을 못 잡는다).
    Future<void> seedFromServer() => firestore
        .collection('users')
        .doc(userId)
        .collection('notifications')
        .doc('n1')
        .set({
      'notificationType': 'comment',
      'postId': 'p1',
      'actorId': 'a1',
      'title': '새 댓글',
      'body': '댓글이 달렸어요',
      'isRead': false,
      'createdAt': DateTime(2026, 1, 1),
    });

    test('읽음으로 바꾸면 서버가 쓴 그 칸이 바뀐다', () async {
      await seedFromServer();
      await firestore
          .collection('users')
          .doc(userId)
          .set({'unreadNotificationCount': 1});

      await repository.markAsRead(userId: userId, notificationId: 'n1');

      final doc = await firestore
          .collection('users')
          .doc(userId)
          .collection('notifications')
          .doc('n1')
          .get();
      expect(doc.data()?['isRead'], isTrue);
    });

    test('모두 읽음은 안 읽은 것을 조회로 찾는다', () async {
      await seedFromServer();
      await repository.markAllAsRead(userId);

      final doc = await firestore
          .collection('users')
          .doc(userId)
          .collection('notifications')
          .doc('n1')
          .get();
      expect(doc.data()?['isRead'], isTrue);
    });

    test('읽는 쪽이 그 칸을 읽는다', () async {
      await seedFromServer();
      await repository.markAsRead(userId: userId, notificationId: 'n1');

      final doc = await firestore
          .collection('users')
          .doc(userId)
          .collection('notifications')
          .doc('n1')
          .get();
      final item =
          CommunityNotificationModel.fromJson(id: doc.id, json: doc.data()!);
      expect(item.isRead, isTrue);
    });

    test('칸이 없으면 안 읽은 것으로 본다', () {
      // 서버가 이 칸을 빠뜨리면 안 읽은 쪽으로 기운다(종이 울린다). 반대로
      // 기울면 알림이 조용히 사라지므로, 이 기울기를 못 박아 둔다.
      final item = CommunityNotificationModel.fromJson(
          id: 'n2', json: const {'createdAt': null});
      expect(item.isRead, isFalse);
    });
  });

  test('서버가 쓰는 이름과 같다', () {
    final server = read('functions/src/communityNotifications.ts');
    expect(server, contains('.collection("$notificationsCollection")'));
    expect(server, contains('$isReadField: false'));
  });

  test('규칙이 그 이름으로 길을 열어 둔다', () {
    final rules = read('firestore.rules');
    expect(rules, contains('match /$notificationsCollection/{notificationId}'));
  });

  // 반복 122·129·131·133·135에서 **목록으로 적은 가드가 다섯 번 놓쳤다.**
  // 그래서 `lib/` 전체를 범위로 본다.
  group('손으로 적은 이름이 없다', () {
    const declaration =
        'lib/features/community/shell/data/community_collections.dart';

    Iterable<File> libFiles() => Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'))
        .where((file) => file.path != declaration);

    test('알림 컬렉션 이름', () {
      // `'notifications'`만으로 보면 안 된다 — 메뉴의 아이콘 이름이 같은 글자다
      // (반복 107: 넓게 잡은 가드가 엉뚱한 것을 집었다). 컬렉션을 여는 꼴만 본다.
      final offenders = libFiles()
          .where((file) =>
              read(file.path).contains("collection('$notificationsCollection')"))
          .map((file) => file.path)
          .toList();
      expect(offenders, isEmpty,
          reason: '$notificationsCollection을 쓴다. 서버가 쓰는 이름과 묶여 있다');
    });

    test('읽었는가 칸 이름', () {
      final offenders = libFiles()
          .where((file) => read(file.path).contains("'$isReadField'"))
          .map((file) => file.path)
          .toList();
      expect(offenders, isEmpty, reason: 'isReadField를 쓴다');
    });
  });

  test('공용 값이 서버와 같은 글자다', () {
    // 값 자체가 바뀌면 위의 서버·규칙 검사가 깨지지만, 여기서 한 번 더
    // 못 박아 둔다(무엇이 틀렸는지 바로 보인다).
    expect(notificationsCollection, 'notifications');
    expect(isReadField, 'isRead');
  });
}
