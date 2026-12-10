// 클립 플레이어의 전체 화면과 조작 단추(오버레이) 숨기기(정리 잡 반복 330).
//
// `ui_control_mixin.dart`는 테스트에서 거의 돌지 않았다(18줄 중 2줄). 깨지면
// 조용하다 - 단추가 영상을 계속 가리거나, 누르는 도중에 사라지거나, 화면을
// 나간 뒤에 남은 타이머가 버려진 플레이어를 깨운다. 영상은 그대로 나온다.
//
// 실행: flutter test test/features/player/ui_control_mixin_test.dart
import 'package:fake_async/fake_async.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/features/collection/clip/player/presentation/view_model/ui_control_mixin.dart';

class _Host extends ChangeNotifier with UiControlMixin {}

void main() {
  test('처음에는 전체 화면이 아니고 단추가 보인다', () {
    final host = _Host();
    expect(host.isFullscreen, isFalse);
    expect(host.overlayVisible, isTrue);
  });

  // 지금 동작: 타이머는 화면을 누르거나 전체 화면을 바꿀 때 처음 돈다.
  test('지금 동작: 아무것도 안 누르면 단추는 숨지 않는다', () {
    fakeAsync((async) {
      final host = _Host();
      var notified = 0;
      host.addListener(() => notified++);

      async.elapse(const Duration(minutes: 1));

      expect(host.overlayVisible, isTrue);
      expect(notified, 0);
    });
  });

  test('화면을 누르면 단추가 보이고 5초 뒤에 숨는다', () {
    fakeAsync((async) {
      final host = _Host();
      var notified = 0;
      host.addListener(() => notified++);

      host.showOverlayTemporarily();
      expect(host.overlayVisible, isTrue);
      expect(notified, 1);

      async.elapse(const Duration(milliseconds: 4999));
      expect(host.overlayVisible, isTrue, reason: '5초가 되기 전에는 그대로');
      expect(notified, 1);

      async.elapse(const Duration(milliseconds: 1));
      expect(host.overlayVisible, isFalse);
      expect(notified, 2, reason: '숨을 때도 화면을 다시 그린다');
    });
  });

  // 단추를 쓰는 도중에 사라지면 안 된다. 누를 때마다 5초를 처음부터 센다.
  test('숨기 전에 다시 누르면 그때부터 5초를 다시 센다', () {
    fakeAsync((async) {
      final host = _Host();
      host.showOverlayTemporarily();
      async.elapse(const Duration(seconds: 3));
      host.showOverlayTemporarily();

      async.elapse(const Duration(milliseconds: 4999));
      expect(host.overlayVisible, isTrue, reason: '처음 누른 때부터 8초 가까이');

      async.elapse(const Duration(milliseconds: 1));
      expect(host.overlayVisible, isFalse);
    });
  });

  test('숨은 뒤에 누르면 다시 보인다', () {
    fakeAsync((async) {
      final host = _Host();
      host.showOverlayTemporarily();
      async.elapse(const Duration(seconds: 5));
      expect(host.overlayVisible, isFalse);

      host.showOverlayTemporarily();
      expect(host.overlayVisible, isTrue);
      async.elapse(const Duration(seconds: 5));
      expect(host.overlayVisible, isFalse);
    });
  });

  group('전체 화면', () {
    test('누를 때마다 바뀌고 화면을 다시 그린다', () {
      fakeAsync((async) {
        final host = _Host();
        var notified = 0;
        host.addListener(() => notified++);

        host.toggleFullscreen();
        expect(host.isFullscreen, isTrue);
        expect(notified, 1);

        host.toggleFullscreen();
        expect(host.isFullscreen, isFalse);
        expect(notified, 2);

        async.elapse(const Duration(seconds: 5));
      });
    });

    // 전체 화면으로 바꾸면 끝내는 단추가 보여야 나올 수 있다.
    test('단추가 숨어 있었어도 바꾸면 다시 보이고 5초 뒤에 숨는다', () {
      fakeAsync((async) {
        final host = _Host();
        host.showOverlayTemporarily();
        async.elapse(const Duration(seconds: 5));
        expect(host.overlayVisible, isFalse);

        host.toggleFullscreen();
        expect(host.overlayVisible, isTrue);

        async.elapse(const Duration(milliseconds: 4999));
        expect(host.overlayVisible, isTrue);
        async.elapse(const Duration(milliseconds: 1));
        expect(host.overlayVisible, isFalse);
        expect(host.isFullscreen, isTrue, reason: '단추만 숨는다');
      });
    });

    test('바꾸면 숨는 시간을 처음부터 센다', () {
      fakeAsync((async) {
        final host = _Host();
        host.showOverlayTemporarily();
        async.elapse(const Duration(seconds: 4));
        host.toggleFullscreen();

        async.elapse(const Duration(seconds: 4));
        expect(host.overlayVisible, isTrue, reason: '먼저 건 타이머는 버렸다');
      });
    });
  });

  // 화면을 나간 뒤에 타이머가 울리면 버려진 플레이어에 알림을 보낸다.
  // ChangeNotifier는 버린 뒤에 쓰면 터진다.
  test('정리하면 남은 타이머가 울리지 않는다', () {
    fakeAsync((async) {
      final host = _Host();
      var notified = 0;
      host.addListener(() => notified++);
      host.showOverlayTemporarily();
      expect(notified, 1);

      host.disposeUiMixin();
      host.dispose();

      async.elapse(const Duration(seconds: 10));
      expect(async.pendingTimers, isEmpty);
      expect(notified, 1);
      expect(host.overlayVisible, isTrue, reason: '숨기는 일도 일어나지 않는다');
    });
  });

  test('타이머를 건 적이 없어도 정리할 수 있다', () {
    final host = _Host();
    expect(host.disposeUiMixin, returnsNormally);
  });
}
