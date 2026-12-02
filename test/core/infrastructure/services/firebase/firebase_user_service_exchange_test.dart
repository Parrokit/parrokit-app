// 환전·탈퇴 부르기와 닉네임으로 사람 찾기(정리 잡 반복 231).
//
// `firebase_user_service.dart`에서 환전(`exchangeCurrency`)은 돈이 오가는데 한 줄도 안 돌았다.
// 서버가 환율로 정하고 장부 키(`exchange_{requestId}`)로 두 번 깎지 않으므로, 앱이 보내는 값이
// 틀리면 두 번 환전되거나 거꾸로 바뀐다.
//
// 묶는 약속:
// - 환전: 방향 이름·수량·**부르는 쪽이 준 요청 id 그대로** 보내고, 서버가 돌려준 두 잔액을 숫자로 받는다
//   / 서버 거절이면 서버 문구로 던진다
// - 탈퇴: 빈 값으로 `deleteAccount`를 부른다
// - 닉네임으로 찾기: 없는 닉네임·uid가 빈 닉네임 문서는 null, 있으면 그 사람 문서
// - 닉네임 가능 여부: 빈 글은 불가, 문서가 있으면 불가
// - 지켜보기: uid가 비면 null 하나
//
// 실행: flutter test test/core/infrastructure/services/firebase/firebase_user_service_exchange_test.dart
import 'package:cloud_functions/cloud_functions.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/infrastructure/services/firebase/firebase_user_service.dart';

class _Functions extends Fake implements FirebaseFunctions {
  Object? answer;
  Object? failWith;
  final calls = <(String, Object?)>[];

  @override
  HttpsCallable httpsCallable(String name, {HttpsCallableOptions? options}) =>
      _Callable(this, name);
}

class _Callable extends Fake implements HttpsCallable {
  _Callable(this.owner, this.name);
  final _Functions owner;
  final String name;

  @override
  Future<HttpsCallableResult<T>> call<T>([dynamic parameters]) async {
    owner.calls.add((name, parameters));
    if (owner.failWith != null) throw owner.failWith!;
    return _Result<T>(owner.answer as T);
  }
}

class _Result<T> extends Fake implements HttpsCallableResult<T> {
  _Result(this.data);
  @override
  final T data;
}

FirebaseFunctionsException _fnError(String code, String message) =>
    // ignore: invalid_use_of_protected_member
    FirebaseFunctionsException(code: code, message: message);

void main() {
  late FakeFirebaseFirestore firestore;
  late _Functions functions;
  late FirebaseUserService service;

  setUp(() {
    firestore = FakeFirebaseFirestore();
    functions = _Functions();
    service = FirebaseUserService(firestore: firestore, functions: functions);
  });

  group('환전', () {
    test('패롯 → 크래커: 방향·수량·받은 요청 id를 그대로 보내고 두 잔액을 받는다', () async {
      functions.answer = {'parrots': 7, 'crackers': 1250.0};
      final balance = await service.exchangeCurrency(
          amount: 3, isParrotsToCrackers: true, requestId: 'req-1');
      final (name, sent) = functions.calls.single;
      expect(name, 'exchangeCurrency');
      expect(sent,
          {'direction': 'parrotsToCrackers', 'amount': 3, 'requestId': 'req-1'});
      expect(balance.parrots, 7);
      expect(balance.crackers, 1250);
    });

    test('크래커 → 패롯 방향 이름', () async {
      functions.answer = {'parrots': 1, 'crackers': 0};
      await service.exchangeCurrency(
          amount: 500, isParrotsToCrackers: false, requestId: 'req-2');
      final sent = functions.calls.single.$2 as Map;
      expect(sent['direction'], 'crackersToParrots');
      expect(sent['amount'], 500);
    });

    test('같은 요청 id로 다시 부르면 같은 id를 보낸다(서버가 두 번 깎지 않게)', () async {
      functions.answer = {'parrots': 1, 'crackers': 2};
      await service.exchangeCurrency(
          amount: 1, isParrotsToCrackers: true, requestId: 'same');
      await service.exchangeCurrency(
          amount: 1, isParrotsToCrackers: true, requestId: 'same');
      expect([for (final c in functions.calls) (c.$2 as Map)['requestId']],
          ['same', 'same']);
    });

    // 문구가 없을 때의 기본 문구(`exchangeFailedMessage`) 갈래는 여기서 못 만든다 -
    // FirebaseFunctionsException 생성자가 message를 꼭 받는다.
    test('서버가 거절하면 서버 문구 그대로 던진다', () async {
      functions.failWith =
          _fnError('failed-precondition', '보유하신 패롯이 부족합니다.');
      await expectLater(
          service.exchangeCurrency(
              amount: 9, isParrotsToCrackers: true, requestId: 'r'),
          throwsA(predicate((e) => '$e'.contains('보유하신 패롯이 부족합니다.'))));
    });
  });

  test('탈퇴는 빈 값으로 deleteAccount를 부른다', () async {
    await service.deleteAccount();
    final (name, sent) = functions.calls.single;
    expect(name, 'deleteAccount');
    expect(sent, isEmpty);
  });

  group('닉네임', () {
    test('닉네임으로 찾기: 없거나 uid가 빈 문서면 null, 있으면 그 사람', () async {
      expect(await service.loadUserDocumentByNickname(''), isNull);
      expect(await service.loadUserDocumentByNickname('없음'), isNull);
      await firestore.collection('nicknames').doc('빈').set({'uid': ''});
      expect(await service.loadUserDocumentByNickname('빈'), isNull);
      await firestore.collection('nicknames').doc('앵무').set({'uid': 'u1'});
      expect(await service.loadUserDocumentByNickname('앵무'), isNull,
          reason: '닉네임은 있어도 사람 문서가 없으면 null');
      await firestore
          .collection('users')
          .doc('u1')
          .set({'parrots': 4, 'displayName': '앵무'});
      final user = await service.loadUserDocumentByNickname('앵무');
      expect(user?.id, 'u1');
      expect(user?.parrots, 4);
    });

    test('가능 여부: 빈 글은 불가, 누가 쓰면 불가', () async {
      expect(await service.isNicknameAvailable(''), isFalse);
      expect(await service.isNicknameAvailable('새이름'), isTrue);
      await firestore.collection('nicknames').doc('새이름').set({'uid': 'u2'});
      expect(await service.isNicknameAvailable('새이름'), isFalse);
    });
  });

  test('사람 문서 메타·지우기', () async {
    await firestore.collection('users').doc('u1').set({'parrots': 1});
    expect(await service.getUserMeta('u1'), {'parrots': 1});
    expect(await service.getUserMeta('nope'), isNull);
    await service.deleteUserDocument(uid: 'u1');
    expect((await firestore.collection('users').doc('u1').get()).exists, isFalse);
  });

  test('지켜보기는 uid가 비면 null 하나', () async {
    expect(await service.watchUserDocument(uid: '').toList(), [null]);
  });
}
