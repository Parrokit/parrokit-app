// 사람 문서를 쓰는 길들(정리 잡 반복 193, 커버리지로 고른 파일).
//
// `firebase_user_service.dart`는 163줄 중 64줄만 테스트에서 돌았다. 안 돌던 곳에
// **데이터를 지키는 약속**이 몰려 있었다:
// - 처음 문서 만들기는 **이미 있으면 아무것도 안 쓴다**(전에는 merge로 덮어 가진
//   패롯·차단 목록·알림 수가 날아갔다)
// - 크래커 더하기는 서버 값 기준이고 패롯은 안 건드린다
// - 차단/해제·알림 토큰은 배열에 더하고 빼기만 한다(다른 칸을 덮지 않는다)
// - 닉네임 풀기는 **내 것일 때만** 지운다
//
// 실행: flutter test test/core/infrastructure/services/firebase/firebase_user_service_data_test.dart
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/infrastructure/services/firebase/firebase_user_service.dart';
import 'package:parrokit/data/models/user.dart';

void main() {
  late FakeFirebaseFirestore firestore;
  late FirebaseUserService service;

  Future<Map<String, dynamic>?> userDoc(String uid) async =>
      (await firestore.collection('users').doc(uid).get()).data();

  setUp(() {
    firestore = FakeFirebaseFirestore();
    service = FirebaseUserService(firestore: firestore);
  });

  group('처음 문서 만들기', () {
    test('없으면 잔액 0·빈 목록으로 만든다', () async {
      await service.initUserDocument(uid: 'u', email: 'a@b.c', photoUrl: 'p');
      final data = (await userDoc('u'))!;
      expect(data['email'], 'a@b.c');
      expect(data['photoUrl'], 'p');
      expect(data['parrots'], 0);
      expect(data[unreadNotificationCountField], 0);
      expect(data['blockedUserIds'], isEmpty);
      expect(data['fcmTokens'], isEmpty);
    });

    test('사진이 없으면 그 칸을 안 쓴다', () async {
      await service.initUserDocument(uid: 'u', email: 'a@b.c');
      expect((await userDoc('u'))!.containsKey('photoUrl'), isFalse);
    });

    test('이미 있으면 아무것도 안 쓴다(가진 것이 날아가지 않는다)', () async {
      await firestore.collection('users').doc('u').set({
        'email': 'old@b.c',
        'parrots': 42,
        'blockedUserIds': ['x'],
        unreadNotificationCountField: 7,
      });
      await service.initUserDocument(uid: 'u', email: 'new@b.c');
      expect(await userDoc('u'), {
        'email': 'old@b.c',
        'parrots': 42,
        'blockedUserIds': ['x'],
        unreadNotificationCountField: 7,
      });
    });
  });

  group('크래커 더하기', () {
    test('서버 값에 더하고 패롯은 그대로 돌려준다', () async {
      await firestore
          .collection('users')
          .doc('u')
          .set({'parrots': 9, 'crackers': 100});
      final result = await service.addCrackers(uid: 'u', delta: 25);
      expect(result.crackers, 125);
      expect(result.parrots, 9);
      final data = (await userDoc('u'))!;
      expect(data['crackers'], 125);
      expect(data['parrots'], 9);
    });

    test('칸이 없으면 0에서 센다', () async {
      await firestore.collection('users').doc('u').set({'email': 'e'});
      final result = await service.addCrackers(uid: 'u', delta: 5);
      expect(result.crackers, 5);
      expect(result.parrots, 0);
    });
  });

  group('차단', () {
    setUp(() async {
      await firestore
          .collection('users')
          .doc('u')
          .set({'blockedUserIds': ['a'], 'parrots': 3});
    });

    test('더하기는 겹치지 않게, 다른 칸은 그대로', () async {
      await service.blockUser(uid: 'u', blockedUserId: 'b');
      await service.blockUser(uid: 'u', blockedUserId: 'b');
      final data = (await userDoc('u'))!;
      expect(data['blockedUserIds'], ['a', 'b']);
      expect(data['parrots'], 3);
    });

    test('풀기는 그 사람만 뺀다', () async {
      await service.blockUser(uid: 'u', blockedUserId: 'b');
      await service.unblockUser(uid: 'u', blockedUserId: 'a');
      expect((await userDoc('u'))!['blockedUserIds'], ['b']);
    });

    test('문서가 없으면 던지고 아무것도 만들지 않는다', () async {
      await expectLater(
          service.blockUser(uid: 'ghost', blockedUserId: 'b'), throwsException);
      await expectLater(service.unblockUser(uid: 'ghost', blockedUserId: 'b'),
          throwsException);
      expect(await userDoc('ghost'), isNull);
    });
  });

  group('알림 토큰', () {
    test('더하고 빼기만 하고 다른 칸은 덮지 않는다', () async {
      await firestore
          .collection('users')
          .doc('u')
          .set({'fcmTokens': ['t1'], 'parrots': 3});
      await service.addFcmToken(uid: 'u', token: 't2');
      await service.addFcmToken(uid: 'u', token: 't2');
      expect((await userDoc('u'))!['fcmTokens'], ['t1', 't2']);
      await service.removeFcmToken(uid: 'u', token: 't1');
      final data = (await userDoc('u'))!;
      expect(data['fcmTokens'], ['t2']);
      expect(data['parrots'], 3);
    });

    test('빈 토큰은 아무것도 안 쓴다', () async {
      await service.addFcmToken(uid: 'u', token: '');
      await service.removeFcmToken(uid: 'u', token: '');
      expect(await userDoc('u'), isNull);
    });
  });

  group('닉네임 풀기', () {
    Future<bool> held(String name) async =>
        (await firestore.collection('nicknames').doc(name).get()).exists;

    test('내 것이면 지운다', () async {
      await firestore.collection('nicknames').doc('앵무').set({'uid': 'u'});
      await service.releaseNickname(uid: 'u', nickname: '앵무');
      expect(await held('앵무'), isFalse);
    });

    test('남이 가져간 것은 건드리지 않는다', () async {
      await firestore.collection('nicknames').doc('앵무').set({'uid': 'other'});
      await service.releaseNickname(uid: 'u', nickname: '앵무');
      expect(await held('앵무'), isTrue);
    });

    test('지금 동작: 주인 칸이 없는 옛 문서는 지운다', () async {
      await firestore.collection('nicknames').doc('앵무').set({'x': 1});
      await service.releaseNickname(uid: 'u', nickname: '앵무');
      expect(await held('앵무'), isFalse);
    });

    test('이름이 없거나 문서가 없으면 아무 일도 없다', () async {
      await service.releaseNickname(uid: 'u', nickname: null);
      await service.releaseNickname(uid: 'u', nickname: '');
      await service.releaseNickname(uid: 'u', nickname: '없음');
      expect(await held('없음'), isFalse);
    });
  });
}
