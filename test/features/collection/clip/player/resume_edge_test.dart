// 돌아왔을 때 영상 끝 가까이를 '끝'으로 보는 경계(정리 잡 반복 609).
//
// 소리 쪽이 알려 주는 자리가 딱 떨어지지 않아서, 끝에서 200ms 안쪽이면
// 처음으로 돌린다. 그 `position >= duration - edge`를 `>`로 바꿔도 다
// 통과했다(기존 테스트는 끝 자체와 넉넉히 앞만 봤다) - 그러면 딱 200ms 앞에서
// 돌아온 영상이 끝에 붙은 채 멈춘다.
//
// 실행: flutter test test/features/collection/clip/player/resume_edge_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/features/collection/clip/player/domain/resume_target.dart';

void main() {
  const duration = Duration(seconds: 8);
  Duration resume(Duration position) => resumeTargetAfterBackground(
        position: position,
        segmentScope: false,
        segmentStart: Duration.zero,
        segmentEnd: duration,
        duration: duration,
      );

  test('끝에서 딱 200ms 앞이면 처음으로', () {
    expect(resume(const Duration(milliseconds: 7800)), Duration.zero);
  });

  test('그보다 1ms라도 앞이면 그 자리 그대로', () {
    expect(resume(const Duration(milliseconds: 7799)),
        const Duration(milliseconds: 7799));
  });
}
