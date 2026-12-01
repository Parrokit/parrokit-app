// 주석 때문에 살아 있는 척하는 가드(정리 잡 반복 165).
//
// 가드가 lib 파일을 `readAsStringSync()`로 **통째로** 읽고 `contains('…')`로 보면,
// 찾는 글자가 그 파일의 **주석에도** 있을 때 문제가 된다. 코드가 사라져도
// 주석이 남아 가드가 통과한다 - 고친 이유를 주석에 적어 두는 이 저장소의
// 버릇과 정면으로 부딪힌다.
//
// 반복 165에서 세 곳을 찾아 주석을 빼고 읽게 고쳤다. 다시 생기지 않게, 통째로
// 읽어 `contains`로 보는 글자가 그 파일 주석에도 있으면 잡는다.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _self = 'test/qa/contains_guard_health_test.dart';

/// [testSource]에서 '통째로 읽고 contains로 보는데, 그 글자가 주석에도 있는'
/// 자리를 찾는다. [readLib]는 lib 파일을 읽는다(테스트에서 바꿔 끼운다).
List<String> _commentBackedGuards(
  String testPath,
  String testSource,
  String? Function(String libPath) readLib,
) {
  final found = <String>[];
  final raw = <String, String>{
    for (final m in RegExp(
            r"final (\w+)\s*=\s*File\(\s*'(lib/[^']+)'\s*\)\s*\.readAsStringSync\(\)\s*;")
        .allMatches(testSource))
      m.group(1)!: m.group(2)!,
  };
  raw.forEach((variable, libPath) {
    final lib = readLib(libPath);
    if (lib == null) return;
    final comments = lib
        .split('\n')
        .where((line) => line.trimLeft().startsWith('//'))
        .join('\n');
    for (final m in RegExp('expect\\(\\s*$variable\\s*,\\s*contains\\(\\s*\'([^\'\$]+)\'\\s*\\)')
        .allMatches(testSource)) {
      final needle = m.group(1)!;
      if (comments.contains(needle)) {
        found.add('$testPath: $libPath의 "$needle"이 주석에도 있다');
      }
    }
  });
  return found;
}

void main() {
  test('통째로 읽어 보는 글자가 주석에 기대지 않는다', () {
    String? readLib(String path) {
      final file = File(path);
      return file.existsSync() ? file.readAsStringSync() : null;
    }

    final offenders = <String>[];
    for (final entity in Directory('test').listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('_test.dart')) continue;
      if (entity.path == _self) continue;
      offenders.addAll(
          _commentBackedGuards(entity.path, entity.readAsStringSync(), readLib));
    }
    expect(offenders, isEmpty,
        reason: '주석 줄을 빼고 읽는다(readAsLinesSync + where(!startsWith("//")))');
  });

  // 이 검사 자체가 살아 있는지(반복 154·155의 교훈).
  group('위 검사의 꼴이 살아 있다', () {
    const lib = '''
// 여기서 rootNavigator: true를 붙인다.
void go() => push(rootNavigator: true);
''';

    test('주석에도 있는 글자를 통째로 읽어 보면 잡는다', () {
      const bad = '''
    final src = File('lib/x.dart').readAsStringSync();
    expect(src, contains('rootNavigator: true'));
''';
      expect(_commentBackedGuards('t', bad, (_) => lib), hasLength(1));
    });

    test('주석에 없는 글자는 두고, 주석을 빼고 읽은 것도 둔다', () {
      const okNeedle = '''
    final src = File('lib/x.dart').readAsStringSync();
    expect(src, contains('void go()'));
''';
      const okStripped = '''
    final src = File('lib/x.dart').readAsLinesSync().where((l) => !l.startsWith('//')).join();
    expect(src, contains('rootNavigator: true'));
''';
      expect(_commentBackedGuards('t', okNeedle, (_) => lib), isEmpty);
      expect(_commentBackedGuards('t', okStripped, (_) => lib), isEmpty);
    });
  });
}
