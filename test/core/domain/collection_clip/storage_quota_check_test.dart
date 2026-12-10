// 서버 저장 자리 묻기: 무엇을 보내고 어떻게 읽는가(정리 잡 반복 274).
//
// `StorageQuotaService.check`는 옮기기 테스트가 모두 가짜로 바꿔서 한 번도 돌지 않았다. 구독 한도의
// 문턱이다. 틀리면 자리가 없는데 올리거나(서버가 거절해 헛수고), 자리가 있는데 막는다.
//
// - `checkStorageQuota`에 올릴 크기만 보낸다(쓴 양·한도는 서버 값만 본다)
// - 답을 읽는다. 허락은 정확히 true일 때만, 숫자는 소수도 정수로, 없으면 0, 단계가 없으면 'free'
// - 서버가 넘어지거나 기다림이 끝나면 막지 않는다(모름 = 허락, 단계 'unknown')
//
// 실행: flutter test test/core/domain/collection_clip/storage_quota_check_test.dart
import 'dart:async';
import 'dart:io';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/domain/collection_clip/data/services/storage_quota_service.dart';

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

void main() {
  late _Functions functions;
  late StorageQuotaService service;

  setUp(() {
    functions = _Functions();
    service = StorageQuotaService(functions: functions);
  });

  test('checkStorageQuota에 올릴 크기만 보낸다(서버에 그 이름이 있다)', () async {
    await service.check(bytes: 1234);
    expect(functions.calls.single.$1, 'checkStorageQuota');
    expect(functions.calls.single.$2, {'bytes': 1234});
    final server = Directory('functions/src')
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.ts'))
        .any((f) => f.readAsStringSync().contains('checkStorageQuota'));
    expect(server, isTrue, reason: '서버 함수 이름이 바뀌었다');
  });

  test('답을 읽는다(소수도 정수로)', () async {
    functions.answer = <Object?, Object?>{
      'allowed': true,
      'usedBytes': 10.0,
      'quotaBytes': 100,
      'remainingBytes': 90.0,
      'tier': 'plus',
    };
    final r = await service.check(bytes: 5);
    expect([r.allowed, r.usedBytes, r.quotaBytes, r.remainingBytes, r.tier],
        [true, 10, 100, 90, 'plus']);
    expect(r.isUnknown, isFalse);
  });

  test('허락은 정확히 true일 때만, 없는 칸은 0, 단계가 없으면 free', () async {
    functions.answer = <Object?, Object?>{'allowed': 'true'};
    final r = await service.check(bytes: 5);
    expect(r.allowed, isFalse);
    expect([r.usedBytes, r.quotaBytes, r.remainingBytes], [0, 0, 0]);
    expect(r.tier, 'free');
    expect(storageQuotaMessage(r), contains('구독하면'));
  });

  test('서버가 넘어지면 막지 않는다(모름)', () async {
    functions.failWith =
        FirebaseFunctionsException(code: 'unavailable', message: 'down');
    final r = await service.check(bytes: 5);
    expect(r.allowed, isTrue);
    expect(r.isUnknown, isTrue);
  });

  test('서버가 대답하지 않으면 기다리다 막지 않는다', () {
    fakeAsync((async) {
      functions.hang = true;
      StorageQuotaResult? r;
      service.check(bytes: 5).then((v) => r = v);
      async.elapse(const Duration(minutes: 2));
      expect(r, isNotNull);
      expect(r!.allowed, isTrue);
      expect(r!.isUnknown, isTrue);
    });
  });
}
