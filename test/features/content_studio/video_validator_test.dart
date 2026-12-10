// 영상 만들기 검사가 빈칸만 든 대사·장면을 빈 것으로 보는지(정리 잡 반복 892).
//
// 이 검사를 보는 테스트가 없어서 두 `.trim()`을 하나씩 빼도 통과했다 - 그러면
// 빈칸만 적은 대사나 장면으로 영상 만들기가 서버까지 간다.
//
// 실행: flutter test test/features/content_studio/video_validator_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/features/content-studio/video/domain/validators/video_validator.dart';

void main() {
  test('대사·장면이 둘 다 빈칸뿐이면 막는다', () {
    expect(
        () =>
            VideoValidator.validatePrompts(dialogue: '  ', scenePrompt: '\n '),
        throwsA(isA<Exception>().having(
            (e) => '$e', 'message', contains('대사나 상황 프롬프트 중 하나는 입력해야 합니다.'))));
  });

  test('하나라도 적혀 있으면 통과한다', () {
    VideoValidator.validatePrompts(dialogue: '  ', scenePrompt: 'park');
    VideoValidator.validatePrompts(dialogue: 'hi', scenePrompt: '   ');
  });
}
