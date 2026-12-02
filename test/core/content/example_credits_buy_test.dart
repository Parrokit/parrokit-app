// 패롯으로 예문·뜻발음 몫을 사는 부르기(정리 잡 반복 239).
//
// `example_credits.dart`에서 사는 일(`ExampleCreditsService.buy`)은 패롯이 깎이는 자리인데 한 줄도
// 안 돌았다. 글귀·값은 `example_credits_test.dart`가 묶었다.
//
// 묶는 약속:
// - 예문은 `buyExampleCredits`, 뜻·발음은 `buyAssistCredits`를 묶음 수와 **요청 id**로 부른다
//   (준 id는 그대로, 안 주면 `ec` 장부 id를 새로 만든다) — 두 번 눌러도 한 번만 깎이게
// - 돌려받은 몫·받은 수·쓴 패롯을 정수로, 없으면 0
// - 서버가 '조건 안 맞음'(패롯 부족 등)과 글을 주면 그 글 그대로, 다른 거절·오류는 뭉뚱그린 말
// - **40초 넘게 기다리면 '늦어요, 다시 눌러도 두 번 안 깎여요'** — 실패라고 단정하지 않는다
//
// 실행: flutter test test/core/content/example_credits_buy_test.dart
import 'dart:async';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/content/example_credits.dart';

class _Functions extends Fake implements FirebaseFunctions {
  Object? answer = const <Object?, Object?>{};
  Object? failWith;
  bool hang = false;
  final calls = <(String, Map)>[];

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
    owner.calls.add((name, Map.of(parameters as Map)));
    if (owner.hang) return Completer<HttpsCallableResult<T>>().future;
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

const _generic = '지금은 받지 못했어요. 잠시 뒤 다시 해 주세요.';

void main() {
  late _Functions functions;
  late ExampleCreditsService service;

  setUp(() {
    functions = _Functions();
    service = ExampleCreditsService(functions: functions);
  });

  test('예문 몫: 묶음 수와 준 요청 id로 부르고, 몫·받은 수·쓴 패롯을 받는다', () async {
    functions.answer = <Object?, Object?>{
      'exampleCredits': 23.0,
      'assistCredits': 99,
      'boughtCredits': 20,
      'spentParrots': 6,
    };
    final result = await service.buy(packs: 2, requestId: 'ec_fixed');
    final (name, sent) = functions.calls.single;
    expect(name, 'buyExampleCredits');
    expect(sent, {'packs': 2, 'requestId': 'ec_fixed'});
    expect(result.credits, 23);
    expect(result.bought, 20);
    expect(result.spent, 6);
  });

  test('뜻·발음 몫은 다른 함수, 몫도 그쪽 값', () async {
    functions.answer = <Object?, Object?>{
      'exampleCredits': 1,
      'assistCredits': 5,
      'boughtCredits': 5,
      'spentParrots': 3,
    };
    final result = await service.buy(assist: true, requestId: 'r');
    expect(functions.calls.single.$1, 'buyAssistCredits');
    expect(result.credits, 5);
  });

  test('요청 id를 안 주면 ec 장부 id를 새로 만들어 보낸다', () async {
    await service.buy();
    await service.buy();
    final ids = [for (final c in functions.calls) c.$2['requestId'] as String];
    expect(ids.every((id) => id.startsWith('ec')), isTrue);
    expect(ids.toSet(), hasLength(2));
    expect(functions.calls.first.$2['packs'], 1);
  });

  test('같은 요청이 두 번 가 돌려받을 것이 없으면 0', () async {
    functions.answer = const <Object?, Object?>{};
    final result = await service.buy(requestId: 'same');
    expect([result.credits, result.bought, result.spent], [0, 0, 0]);
  });

  test('서버가 조건 안 맞음과 글을 주면 그 글 그대로', () async {
    functions.failWith = _fnError('failed-precondition', '패롯이 모자라요.');
    await expectLater(
        service.buy(),
        throwsA(isA<ExampleCreditsFailed>()
            .having((e) => e.message, 'message', '패롯이 모자라요.')));
  });

  test('다른 거절이나 글 없는 거절, 그 밖의 오류는 뭉뚱그린 말', () async {
    for (final error in [
      _fnError('permission-denied', '권한 없음'),
      _fnError('failed-precondition', ''),
      StateError('boom'),
    ]) {
      functions.failWith = error;
      await expectLater(
          service.buy(),
          throwsA(isA<ExampleCreditsFailed>()
              .having((e) => e.message, 'message', _generic)),
          reason: '$error');
    }
  });

  test('40초 넘게 답이 없으면 실패라 단정하지 않고 늦다고 알린다', () {
    fakeAsync((async) {
      functions.hang = true;
      Object? caught;
      service.buy(requestId: 'slow').catchError((Object e) {
        caught = e;
        return const ExampleCreditsResult(credits: 0, bought: 0, spent: 0);
      });
      async.elapse(buyCallTimeout - const Duration(seconds: 1));
      expect(caught, isNull);
      async.elapse(const Duration(seconds: 1));
      expect(caught, isA<ExampleCreditsFailed>());
      expect(
          (caught as ExampleCreditsFailed).message, exampleCreditSlowMessage);
    });
  });
}
