// 클립 저장 검사(`validateForm`)가 폴더 없음·길이 모름을 막는지(정리 잡 반복 653).
//
// `form.collectionName == null || …trim().isEmpty`와 `form.durationMs == null ||
// … <= 0`을 `&&`로 바꿔도 테스트가 다 통과했다. 기존 테스트는 버튼 아래 안내
// (`blockedReason`)로 폴더를 보고, 저장 검사에는 폴더와 길이를 늘 채워 줬다.
// 그러면 폴더 없이 저장이 지나가고, 길이를 모르는 영상은 `durationMs!`에서 넘어진다.
//
// 실행: flutter test test/features/content_studio/clip_validator_form_gaps_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/features/content-studio/captioning/domain/models/clip_form_data.dart';
import 'package:parrokit/features/content-studio/captioning/domain/validators/clip_validator.dart';

void main() {
  const segment = SegmentInput(
    start: '00:00.000',
    end: '00:01.000',
    original: 'Hi',
    pron: '하이',
    ko: '안녕',
  );

  ValidationResult check({Object? folder = '여행', Object? durationMs = 5000}) =>
      ClipValidator().validateForm(ClipFormData(
        filePath: '/v.mp4',
        collectionName: folder as String?,
        clipTitle: '제목',
        durationMs: durationMs as int?,
        segments: const [segment],
      ));

  test('다 채우면 지나간다', () {
    expect(check().isValid, isTrue);
  });

  test('폴더가 없거나 공백뿐이면 막는다', () {
    for (final folder in [null, '', '   ']) {
      final result = check(folder: folder);
      expect(result.isValid, isFalse, reason: '$folder');
      expect(result.errorMessage, ClipValidator.noFolderMessage);
    }
  });

  test('영상 길이를 모르거나 0 이하면 막는다(넘어지지 않는다)', () {
    for (final ms in [null, 0, -1]) {
      final result = check(durationMs: ms);
      expect(result.isValid, isFalse, reason: '$ms');
      expect(result.errorMessage, contains('영상 길이를 읽지 못했어요'));
    }
  });
}
