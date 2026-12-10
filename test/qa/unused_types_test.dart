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

/// 지금 아무도 부르지 않는 타입. 반복 404에 찾은 여덟을 사용자 승인으로
/// 지웠다(2026-12-04). 새로 생기면 여기 적고 사용자에게 알린다.
///
/// - `PreviewPaywallPresenter`: 2026-12-09 개발 빌드도 진짜 Paywall을 띄우게
///   바꾼 뒤(사용자 요청) 앱에서 고르는 곳이 없다. 미리보기 시트와 함께
///   지울지는 사용자 몫이다.
const _knownUnused = <String>{'PreviewPaywallPresenter'};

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
