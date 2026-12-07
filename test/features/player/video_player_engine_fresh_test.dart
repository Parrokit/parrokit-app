// video_player 엔진(아이폰 밖에서 쓰는 쪽)의 '재생 중'(정리 잡 반복 681).
//
// `isPlaying => isReady && _controller!.value.isPlaying`. 열기 전(컨트롤러 없음)을
// 아무도 안 봐서 `||`로 바꿔도 통과했다 - 그러면 열기 전에 물으면 `_controller!`에서
// 넘어지고, 연 뒤에는 멈춰 있어도 늘 '재생 중'이 된다.
//
// 실행: flutter test test/features/player/video_player_engine_fresh_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/features/collection/clip/player/presentation/engine/clip_player_engine.dart';

void main() {
  test('열기 전에는 준비 안 됨·재생 안 함이고 넘어지지 않는다', () {
    final engine = VideoPlayerEngine();
    addTearDown(engine.dispose);
    expect(engine.isReady, isFalse);
    expect(engine.isPlaying, isFalse);
  });
}
