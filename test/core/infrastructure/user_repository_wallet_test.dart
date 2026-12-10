// 지갑을 바꾸는 길: 서버가 돌려준 잔액으로 기기 캐시를 맞춘다
// (정리 잡 반복 192, 커버리지 0%였던 파일 묶기).
//
// `user_repository.dart`는 실제 커버리지를 재 보니 **197줄 중 0줄**이 테스트에서
// 돌았다. 그 안의 돈 길 셋(`addCoins`·`addCrackers`·`exchangeCurrency`)을 묶는다.
// 셋 다 주석에 적힌 원칙이 같다: **서버 값 기준으로 바꾸고, 서버가 돌려준 값으로
// 캐시를 맞춘다**(전에는 캐시 값을 먼저 바꿔 서버에 통째로 써서, 서버 쪽 변화를
// 지우거나 실패해도 캐시만 바뀌었다). 이 원칙이 깨지면 화면 잔액이 서버와 어긋난다.
//
// 실행: flutter test test/core/infrastructure/user_repository_wallet_test.dart
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/infrastructure/repositories/user_repository.dart';
import 'package:parrokit/core/infrastructure/services/firebase/firebase_auth_service.dart';
import 'package:parrokit/core/infrastructure/services/firebase/firebase_user_service.dart';
import 'package:parrokit/core/infrastructure/services/sso/apple_sso_service.dart';
import 'package:parrokit/core/infrastructure/services/sso/google_sso_service.dart';
import 'package:parrokit/core/infrastructure/services/sso/kakao_sso_service.dart';
import 'package:parrokit/core/infrastructure/services/sso/naver_sso_service.dart';
import 'package:parrokit/data/local/prefs/user_prefs.dart';
import 'package:parrokit/data/models/user.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _User implements fb.User {
  _User(this.uid);
  @override
  final String uid;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Auth implements FirebaseAuthService {
  fb.User? user;
  @override
  fb.User? get currentUser => user;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// 서버. 부른 값을 적어 두고 정해 둔 잔액을 돌려준다.
class _Server implements FirebaseUserService {
  ({int parrots, int crackers}) balance = (parrots: 0, crackers: 0);
  Object? failWith;
  final calls = <String>[];

  Future<({int parrots, int crackers})> _answer(String call) async {
    calls.add(call);
    if (failWith != null) throw failWith!;
    return balance;
  }

  @override
  Future<({int parrots, int crackers})> addParrots(
          {required String uid, required int delta}) =>
      _answer('addParrots $uid $delta');

  @override
  Future<({int parrots, int crackers})> addCrackers(
          {required String uid, required int delta}) =>
      _answer('addCrackers $uid $delta');

  @override
  Future<({int parrots, int crackers})> exchangeCurrency(
          {required int amount,
          required bool isParrotsToCrackers,
          required String requestId}) =>
      _answer('exchange $amount $isParrotsToCrackers $requestId');

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Google implements GoogleSsoService {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Kakao implements KakaoSsoService {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Naver implements NaverSsoService {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Apple implements AppleSsoService {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late UserPrefs prefs;
  late _Auth auth;
  late _Server server;
  late UserRepository repo;

  Future<void> cache(AppUser user) => prefs.saveUser(user);

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = UserPrefs(await SharedPreferences.getInstance());
    auth = _Auth();
    server = _Server();
    repo = UserRepository(prefs, auth, server,
        googleSsoService: _Google(),
        kakaoSsoService: _Kakao(),
        naverSsoService: _Naver(),
        appleSsoService: _Apple());
  });

  group('패롯 더하기(addCoins)', () {
    test('서버가 돌려준 두 잔액으로 캐시를 맞춘다(캐시 값에 더하지 않는다)', () async {
      await cache(const AppUser(id: 'u1', parrots: 5, crackers: 100));
      server.balance = (parrots: 50, crackers: 999);
      final updated = await repo.addCoins(3);
      expect(server.calls, ['addParrots u1 3']);
      expect(updated!.parrots, 50);
      expect(updated.crackers, 999, reason: '서버 쪽 크래커 변화도 따라온다');
      expect(prefs.loadUser()!.parrots, 50);
      expect(prefs.loadUser()!.crackers, 999);
    });

    test('서버가 실패하면 캐시는 그대로다', () async {
      await cache(const AppUser(id: 'u1', parrots: 5, crackers: 100));
      server.failWith = StateError('down');
      await expectLater(repo.addCoins(3), throwsStateError);
      expect(prefs.loadUser()!.parrots, 5);
      expect(prefs.loadUser()!.crackers, 100);
    });

    test('캐시에 사람이 없으면 서버를 부르지 않고 null', () async {
      expect(await repo.addCoins(3), isNull);
      expect(server.calls, isEmpty);
    });
  });

  group('크래커 더하기(addCrackers, 연습 보상)', () {
    test('로그인했으면 서버 값으로 맞춘다', () async {
      auth.user = _User('u1');
      await cache(const AppUser(id: 'u1', parrots: 5, crackers: 100));
      server.balance = (parrots: 6, crackers: 130);
      final updated = await repo.addCrackers(10);
      expect(server.calls, ['addCrackers u1 10']);
      expect(updated!.crackers, 130);
      expect(updated.parrots, 6);
      expect(prefs.loadUser()!.crackers, 130);
    });

    test('지금 동작: 로그인 안 했으면 서버 없이 기기에만 더한다', () async {
      await cache(const AppUser(id: 'guest', parrots: 5, crackers: 100));
      final updated = await repo.addCrackers(10);
      expect(server.calls, isEmpty);
      expect(updated!.crackers, 110);
      expect(updated.parrots, 5);
      expect(prefs.loadUser()!.crackers, 110);
    });

    test('서버가 실패하면 캐시는 그대로다', () async {
      auth.user = _User('u1');
      await cache(const AppUser(id: 'u1', parrots: 5, crackers: 100));
      server.failWith = StateError('down');
      await expectLater(repo.addCrackers(10), throwsStateError);
      expect(prefs.loadUser()!.crackers, 100);
    });

    test('캐시에 사람이 없으면 null', () async {
      auth.user = _User('u1');
      expect(await repo.addCrackers(10), isNull);
      expect(server.calls, isEmpty);
    });
  });

  group('환전(exchangeCurrency)', () {
    test('보낼 양과 요청 id만 서버에 넘기고, 받을 양은 서버 잔액으로 맞춘다', () async {
      auth.user = _User('u1');
      await cache(const AppUser(id: 'u1', parrots: 10, crackers: 0));
      server.balance = (parrots: 9, crackers: 1000);
      await repo.exchangeCurrency(
        amountToDeduct: 1,
        // 화면 표시용 - 서버에 안 넘긴다(환율은 서버가 정한다).
        amountToAdd: 123456,
        isParrotsToCrackers: true,
        requestId: 'ex_0001',
      );
      expect(server.calls, ['exchange 1 true ex_0001']);
      expect(prefs.loadUser()!.parrots, 9);
      expect(prefs.loadUser()!.crackers, 1000);
    });

    test('로그인 안 했으면 서버를 부르지 않고 던진다', () async {
      await cache(const AppUser(id: 'guest', parrots: 10));
      await expectLater(
        repo.exchangeCurrency(
            amountToDeduct: 1,
            amountToAdd: 1000,
            isParrotsToCrackers: true,
            requestId: 'ex_0001'),
        throwsException,
      );
      expect(server.calls, isEmpty);
      expect(prefs.loadUser()!.parrots, 10);
    });

    test('서버가 실패하면 캐시는 그대로다', () async {
      auth.user = _User('u1');
      await cache(const AppUser(id: 'u1', parrots: 10, crackers: 0));
      server.failWith = StateError('down');
      await expectLater(
        repo.exchangeCurrency(
            amountToDeduct: 1,
            amountToAdd: 1000,
            isParrotsToCrackers: true,
            requestId: 'ex_0001'),
        throwsStateError,
      );
      expect(prefs.loadUser()!.parrots, 10);
      expect(prefs.loadUser()!.crackers, 0);
    });
  });
}
