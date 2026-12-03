// lib에서 **아무도 부르지 않는 타입**을 범위로 잰다(정리 잡 반복 404).
//
// 지우지 않는다(`dead-code-cleanup` 규칙: 승인 받은 것만 지운다). 여기 목록은
// '알고 있는 것'이고, 새로 생기거나 누가 쓰기 시작하면 이 테스트가 깨진다.
// 깨지면 목록과 `refactor-notes.md`를 같이 고친다.
//
// '부른다'는 그 이름이 **다른 lib 파일**에, 또는 같은 파일의 **자기 몸통
// 밖**에 나온다는 뜻이다. 자기 `State<이름>`과 주석은 세지 않는다.
//
// 실행: flutter test test/qa/unused_types_test.dart
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// 사용자가 아직 커밋하지 않은 앵무새 작업. 그 안의 타입은 판단하지 않는다.
/// 다른 타입을 **부르는 쪽**으로는 센다(빼 버리면 그 파일만 쓰는 것이 걸린다).
const _userWorkInProgress = {
  'nest_preview.dart',
  'stage_preview_screen.dart',
  'parrot_frames.dart',
};

/// 지금 아무도 부르지 않는 타입. 지울 후보(승인 필요).
const _knownUnused = {
  // 쇼츠 자동 넘기기 단추. 첫 커밋부터 있었고 부르는 곳이 없다.
  'AutoNextButton',
  // 홈 오늘 연습 요약 파일(반복 377에 적음). 파일째 안 쓴다.
  'DailyGoalDialog',
  'TodayPracticeSummary',
  // 반복 377 전에 적어 둔 것.
  'EditStep',
  'PlayMode',
  // 재생 속도 목록. 2025-12-26 정리 뒤로 lib에서 안 부른다(테스트만).
  'PlaybackRates',
  // 기기 보상 장부. 서버로 옮긴 뒤 테스트만 쓴다(이미 적음).
  'RewardLedger',
  // 예문 창. 2026-11-17에 낱말 고치기 창으로 합치며 부르는 곳이 없어졌다.
  'WordExampleDialog',
};

final _decl = RegExp(
    r'^(?:abstract |final |sealed |base )*(?:class|enum|mixin) ([A-Z]\w*)',
    multiLine: true);

String _withoutComments(String source) => source
    .split('\n')
    .where((line) => !line.trimLeft().startsWith('//'))
    .join('\n');

/// [sources]에서 아무도 부르지 않는 타입 이름. 키는 파일 경로.
/// [skip]에 든 파일의 타입은 판단하지 않는다.
Set<String> unusedTypes(Map<String, String> sources,
    {bool Function(String path)? skip}) {
  final unused = <String>{};
  for (final MapEntry(key: path, value: source) in sources.entries) {
    if (skip?.call(path) ?? false) continue;
    for (final match in _decl.allMatches(source)) {
      final name = match.group(1)!;
      final start = match.start;
      final brace = source.indexOf('{', start);
      final lineEnd = source.indexOf('\n', start);
      final close = source.indexOf('}', brace);
      int end;
      if (close != -1 && lineEnd != -1 && close < lineEnd) {
        end = close + 1; // 한 줄짜리 enum
      } else {
        final e = source.indexOf('\n}', start);
        end = e == -1 ? source.length : e + 2;
      }
      final word = RegExp('\\b$name\\b');
      final rest = (source.substring(0, start) + source.substring(end))
          .replaceAll('State<$name>', '');
      final used = word.hasMatch(rest) ||
          sources.entries.any((e) => e.key != path && word.hasMatch(e.value));
      if (!used) unused.add(name);
    }
  }
  return unused;
}

Map<String, String> _libSources() => {
      for (final file in Directory('lib')
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) =>
              f.path.endsWith('.dart') &&
              !f.path.endsWith('.g.dart') &&
              !f.path.endsWith('.freezed.dart')))
        file.path: _withoutComments(file.readAsStringSync()),
    };

void main() {
  test('아무도 부르지 않는 타입은 알고 있는 것뿐이다', () {
    expect(
        unusedTypes(_libSources(),
            skip: (path) => _userWorkInProgress.contains(path.split('/').last)),
        _knownUnused);
  });

  // 쇼츠 영상의 '꽉 채우기'(FitMode.cover) 갈래. 부르는 쪽이 fitMode를 넘기지
  // 않아 늘 기본값(contain)이다. 타입은 쓰이므로 위 셈에 안 걸린다.
  test('쇼츠의 fitMode를 넘기는 곳이 없다', () {
    final passing = _libSources()
        .entries
        .where((e) => e.value.contains('fitMode:'))
        .map((e) => e.key);
    expect(passing, isEmpty);
  });

  // 뒷소리 처리기(`_BgAudioHandler`)의 `setClip`·`setLoop`(반복 422).
  // 처리기는 밖에서 `AudioHandler` 타입으로만 받고 `customAction`도 없어서
  // 이 둘에 닿을 길이 없다. 첫 커밋부터 있었고(2025-11-22에 손봄) 지우지 않았다
  // (승인 필요). 누가 부르기 시작하면 여기서 깨진다 - 목록과 노트를 고친다.
  test('뒷소리 처리기의 setClip·setLoop는 아무도 부르지 않는다', () {
    const home = 'audio_bg.dart';
    final sources = _libSources();
    final declared = sources.entries
        .where((e) => e.key.endsWith('/$home'))
        .map((e) => e.value)
        .single;
    expect(declared, contains('Future<void> setClip('));
    expect(declared, contains('Future<void> setLoop('));
    final call = RegExp(r"""\.(setClip|setLoop)\(|['"](setClip|setLoop)['"]""");
    final callers = [
      for (final e in sources.entries)
        if (!e.key.endsWith('/$home') && call.hasMatch(e.value)) e.key,
    ];
    expect(callers, isEmpty);
    expect(declared, isNot(contains('customAction')));
  });

  group('재는 법', () {
    test('다른 파일이 부르면 빠진다', () {
      expect(
          unusedTypes({
            'a.dart': 'class Lonely {\n  const Lonely();\n}\n',
            'b.dart': 'final x = Lonely();\n',
          }),
          isEmpty);
    });

    test('같은 파일이라도 몸통 밖에서 부르면 빠진다', () {
      expect(
          unusedTypes({
            'a.dart':
                'class Inner {\n}\n\nclass Outer {\n  final Inner i;\n}\n',
            'b.dart': 'Outer? o;\n',
          }),
          isEmpty);
    });

    test('자기 몸통과 자기 State만 부르면 안 쓰는 것이다', () {
      expect(
          unusedTypes({
            'a.dart': 'class Button extends StatefulWidget {\n'
                '  const Button();\n'
                '  State<Button> createState() => _ButtonState();\n'
                '}\n\n'
                'class _ButtonState extends State<Button> {\n}\n',
          }),
          {'Button'});
    });

    test('판단하지 않는 파일도 부르는 쪽으로는 센다', () {
      final sources = {
        'mine.dart': 'class Draft {\n}\n\nfinal d = Used();\n',
        'a.dart': 'class Used {\n}\n',
      };
      expect(unusedTypes(sources, skip: (p) => p == 'mine.dart'), isEmpty);
    });

    test('한 줄짜리 enum도 잰다', () {
      expect(unusedTypes({'a.dart': 'enum Mode { a, b }\n'}), {'Mode'});
    });
  });
}
