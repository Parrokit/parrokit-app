// 광고를 본 뒤 서버가 넣어 준 패롯이 잔액에 닿기를 기다리는 길(정리 잡 반복 774).
// 이 길은 출시 빌드에서만 돌아 테스트가 닿지 않았다. 밖으로 꺼낸 뒤 묶는다.
// - 잔액이 오르면 곧장 참(덮개가 '짜잔'으로 바뀐다)
// - 오르지 않고 기다림이 끝나면 거짓('곧 받아요' 안내)
// - 끝나면 더 듣지 않는다
import 'package:fake_async/fake_async.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/state/provider/user_provider.dart';
import 'package:parrokit/features/settings/more/presentation/sections/ad_reward_button.dart';

class _User extends ChangeNotifier implements UserProvider {
  int value = 10;
  int listeners = 0;

  @override
  int get coins => value;

  void credit(int amount) {
    value += amount;
    notifyListeners();
  }

  @override
  void addListener(VoidCallback listener) {
    listeners++;
    super.addListener(listener);
  }

  @override
  void removeListener(VoidCallback listener) {
    listeners--;
    super.removeListener(listener);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('잔액이 오르면 기다림을 끝내고 참을 돌려준다', () {
    fakeAsync((async) {
      final user = _User();
      bool? arrived;
      waitForCoinsToRise(user).then((v) => arrived = v);
      async.flushMicrotasks();
      expect(arrived, isNull, reason: '아직 안 올랐다');

      user.credit(3);
      async.flushMicrotasks();
      expect(arrived, isTrue);
      expect(user.listeners, 0, reason: '끝나면 더 듣지 않는다');
    });
  });

  test('같은 값으로 알림만 오면 계속 기다린다', () {
    fakeAsync((async) {
      final user = _User();
      bool? arrived;
      waitForCoinsToRise(user).then((v) => arrived = v);
      user.credit(0);
      async.flushMicrotasks();
      expect(arrived, isNull);
      async.elapse(const Duration(seconds: 21));
      expect(arrived, isFalse);
    });
  });

  test('기다림이 끝날 때까지 안 오르면 거짓을 돌려주고 듣기를 멈춘다', () {
    fakeAsync((async) {
      final user = _User();
      bool? arrived;
      waitForCoinsToRise(user, timeout: const Duration(seconds: 5))
          .then((v) => arrived = v);
      async.elapse(const Duration(seconds: 4));
      expect(arrived, isNull);
      async.elapse(const Duration(seconds: 2));
      expect(arrived, isFalse);
      expect(user.listeners, 0);

      // 늦게 올라도 이미 끝난 기다림은 다시 끝나지 않는다(두 번 끝내면 던진다).
      user.credit(3);
      async.flushMicrotasks();
      expect(arrived, isFalse);
    });
  });
}
