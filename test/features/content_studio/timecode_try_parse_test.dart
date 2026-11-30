// 사람이 치는 칸에서 쓰는 '터지지 않는' 타임코드 바꾸기(정리 잡 반복 116).
//
// `parseToMs`는 모양이 틀리면 **터진다**(`firstMatch(...)!`). 그래서 사람이
// 치는 칸은 늘 `tryParseToMs`로 불러야 한다. 전에는 그 여덟 줄이 **세 곳에
// 글자까지 같게** 있었다(구간 고치기 mixin, 구간 카드, 고른 파일 화면) —
// 한 곳만 `try`를 빠뜨리면 **그 칸에서 치다 만 글에 앱이 터진다.**
//
// 실행: flutter test test/features/content_studio/timecode_try_parse_test.dart
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/features/content-studio/captioning/domain/utils/timecode_service.dart';

void main() {
  test('바른 모양을 ms로 바꾼다', () {
    expect(TimecodeService.tryParseToMs('00:00.000'), 0);
    expect(TimecodeService.tryParseToMs('01:02.003'), 62003);
    expect(TimecodeService.tryParseToMs('59:59.999'), 3599999);
  });

  test('앞뒤 공백은 다듬는다', () {
    expect(TimecodeService.tryParseToMs('  01:02.003  '), 62003);
  });

  test('빈 글이나 공백만이면 null이다', () {
    expect(TimecodeService.tryParseToMs(''), isNull);
    expect(TimecodeService.tryParseToMs('   '), isNull);
  });

  // 치다 만 글이 바로 이 길로 온다. 여기서 터지면 칸에 글자를 지우는 중에
  // 앱이 죽는다.
  test('치다 만 글이나 모양이 아니면 null이다', () {
    for (final bad in [
      '12:3',
      '1:02.003',
      '01:02.03',
      '01:02',
      '01-02.003',
      '사람이 적은 글',
      '00:00.0000',
      '000:00.000',
    ]) {
      expect(TimecodeService.tryParseToMs(bad), isNull, reason: bad);
    }
  });

  // 터지는 쪽은 그대로 둔다. 저장할 때처럼 이미 모양을 맞춘 글에는 그쪽을
  // 쓴다(clip_save_service).
  test('엄한 쪽은 그대로 터진다', () {
    expect(() => TimecodeService().parseToMs('12:3'), throwsA(anything));
  });

  group('손으로 적어 둔 곳이 없다', () {
    String code(String path) => File(path)
        .readAsLinesSync()
        .where((line) => !line.trimLeft().startsWith('//'))
        .join('\n');

    // 자리를 이름으로 적지 않고 **범위로** 본다(반복 101). `parseToMs`를
    // `try`로 감싸는 자리는 한 곳뿐이어야 한다.
    test('감싸는 곳이 lib 전체에 한 곳뿐이다', () {
      final owners = Directory('lib')
          .listSync(recursive: true)
          .whereType<File>()
          .where((file) => file.path.endsWith('.dart'))
          .where((file) {
            final source = code(file.path);
            return source.contains('TimecodeService().parseToMs(');
          })
          .map((file) => file.path)
          .toList();
      expect(owners, [
        'lib/features/content-studio/captioning/domain/utils/timecode_service.dart',
      ]);
    });

    test('세 자리가 공용 것을 부른다', () {
      for (final path in [
        'lib/features/content-studio/captioning/presentation/providers/mixins/edit_segment_mixin.dart',
        'lib/features/content-studio/captioning/presentation/widgets/segment_card.dart',
        'lib/features/content-studio/captioning/presentation/widgets/picked_state.dart',
      ]) {
        expect(code(path), contains('TimecodeService.tryParseToMs(value)'),
            reason: path);
      }
    });

    // 세 가지 막음을 다 갖는다. 하나라도 빠지면 치다 만 글에 터진다.
    test('다듬기·빈 글·터짐을 다 본다', () {
      final source = code(
          'lib/features/content-studio/captioning/domain/utils/timecode_service.dart');
      final at = source.indexOf('static int? tryParseToMs(');
      expect(at, greaterThan(0));
      final body = source.substring(at, source.indexOf('\n  }', at));
      expect(body, contains('value.trim()'));
      expect(body, contains('if (text.isEmpty) return null;'));
      expect(body, contains('try {'));
      expect(body, contains('catch (_) {'));
    });
  });
}
