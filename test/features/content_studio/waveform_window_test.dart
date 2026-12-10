// 자막 파형 막대가 한 화면에 보이는 길이(정리 잡 반복 306).
//
// 재생 따라가기·처음 자리·막대 그리기·끌기·누르기 여섯 자리가 같은 두 줄을
// 따로 적었다. 끌 때와 그릴 때 창 길이가 다르면 누른 자리와 옮겨 가는 자리가
// 어긋난다.
//
// 실행: flutter test test/features/content_studio/waveform_window_test.dart
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/features/content-studio/captioning/presentation/widgets/audio_waveform_bar.dart';

void main() {
  test('확대하지 않으면 영상 전체', () {
    expect(waveformWindowMs(60000, 1), 60000);
  });

  test('확대하면 그만큼 짧아진다', () {
    expect(waveformWindowMs(60000, 4), 15000);
    // 나누어 떨어지지 않으면 버린다.
    expect(waveformWindowMs(10001, 3), 3333);
  });

  test('아무리 확대해도 3초 아래로는 안 줄어든다', () {
    expect(minWaveformWindowMs, 3000);
    expect(waveformWindowMs(60000, 100), 3000);
  });

  test('영상이 3초보다 짧으면 영상 길이가 아래 끝', () {
    expect(waveformWindowMs(2000, 10), 2000);
  });

  test('축소해도 영상 길이를 넘지 않는다', () {
    expect(waveformWindowMs(60000, 0.5), 60000);
  });

  test('길이를 모르면(0) 0', () {
    expect(waveformWindowMs(0, 2), 0);
  });

  test('여섯 자리가 같은 함수를 쓰고 식을 따로 적지 않는다', () {
    final code = File(
            'lib/features/content-studio/captioning/presentation/widgets/audio_waveform_bar.dart')
        .readAsLinesSync()
        .where((l) => !l.trimLeft().startsWith('//'))
        .join('\n');
    expect('waveformWindowMs(durMs, widget.zoomFactor)'.allMatches(code).length,
        6);
    expect('/ widget.zoomFactor'.allMatches(code), isEmpty);
    expect('math.min(3000'.allMatches(code), isEmpty);
  });

  // 영상 고른 뒤 화면(picked_state)의 미세 조정 막대도 같은 창 길이로 픽셀을
  // ms로 바꾼다. 반복 306 때 이 일곱째 자리를 놓쳤다(정리 잡 반복 468).
  test('미세 조정 막대도 같은 함수를 쓰고 3초를 손으로 적지 않는다', () {
    final code = File(
            'lib/features/content-studio/captioning/presentation/widgets/picked_state.dart')
        .readAsLinesSync()
        .where((l) => !l.trimLeft().startsWith('//'))
        .join('\n');
    expect(
        'waveformWindowMs(durationMs, _zoomFactor)'.allMatches(code).length, 1);
    expect('/ _zoomFactor'.allMatches(code), isEmpty);
    expect(RegExp(r'3000(\.0)?\b').allMatches(code), isEmpty);
  });
}
