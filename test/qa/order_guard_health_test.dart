// 차례를 보는 가드가 조용히 죽지 않게(정리 잡 반복 164).
//
// 많은 가드가 소스를 `indexOf`로 훑어 **무엇이 무엇보다 먼저**인지 본다.
// 그런데 `indexOf`는 못 찾으면 `-1`을 준다. **앞서야 하는 쪽**이 사라지면
// `-1 < 어떤 수`가 참이 되어 가드가 **조용히 통과한다** - 키나 함수 이름을
// 바꾸는 정리 한 번에 가드가 죽고 아무도 모른다.
//
// 반복 164에서 실제로 하나를 찾았다(`word_example_fill_test`: 단어 칸·예문 칸의
// 키 이름을 바꿔도 통과). 그래서 테스트 전체를 훑어, `indexOf`로 잡은 자리를
// 차례 비교의 **앞쪽**에 쓰면서 '찾았다'를 확인하지 않는 곳을 잡는다.
//
// - `expect(a, lessThan(b))` - `a`가 앞쪽
// - `expect(a, greaterThan(b))` - `b`가 앞쪽
// '찾았다'는 `greaterThan(-1)`·`greaterThan(0)`·`greaterThanOrEqualTo(0)`·
// `isNot(-1)`·`isNonNegative`·`isPositive` 중 하나.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _self = 'test/qa/order_guard_health_test.dart';

List<String> _silentOrderGuards(String path, String source) {
  final found = <String>[];
  final parts = source.split(RegExp(r'\n\s*(?:test|testWidgets)\('));
  for (final part in parts.skip(1)) {
    final positions = {
      for (final m
          in RegExp(r'(?:final|var)\s+(\w+)\s*=\s*[^;\n]*\.indexOf\(').allMatches(part))
        m.group(1)!,
    };
    if (positions.isEmpty) continue;
    final checked = {
      for (final v in positions)
        if (RegExp('expect\\(\\s*$v\\s*,\\s*(greaterThan\\((-1|0)\\)|'
                'greaterThanOrEqualTo\\(0\\)|isNot\\(-1\\)|isNonNegative|isPositive)')
            .hasMatch(part))
          v,
    };
    final name = part.split('\n').first;
    for (final m in RegExp(r'expect\(\s*(\w+)\s*,\s*lessThan(?:OrEqualTo)?\(\s*(\w+)\s*\)')
        .allMatches(part)) {
      final first = m.group(1)!;
      if (positions.contains(first) && !checked.contains(first)) {
        found.add('$path: $first를 찾았는지 안 본다 :: $name');
      }
    }
    for (final m
        in RegExp(r'expect\(\s*(\w+)\s*,\s*greaterThan(?:OrEqualTo)?\(\s*(\w+)\s*\)')
            .allMatches(part)) {
      final first = m.group(2)!;
      if (positions.contains(first) && !checked.contains(first)) {
        found.add('$path: $first를 찾았는지 안 본다 :: $name');
      }
    }
  }
  return found;
}

void main() {
  test('차례를 보는 가드가 앞쪽을 찾았는지 먼저 본다', () {
    final offenders = <String>[];
    for (final entity in Directory('test').listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('_test.dart')) continue;
      if (entity.path == _self) continue;
      offenders.addAll(_silentOrderGuards(entity.path, entity.readAsStringSync()));
    }
    expect(offenders, isEmpty,
        reason: '앞쪽 자리에 expect(x, greaterThan(-1))을 먼저 둔다');
  });

  // 이 검사 자체가 살아 있는지(반복 154·155의 교훈).
  group('위 검사의 꼴이 살아 있다', () {
    test('확인 없는 앞쪽을 잡는다', () {
      const bad = '''

  test('x', () {
    final a = src.indexOf('A');
    final b = src.indexOf('B');
    expect(b, greaterThan(-1));
    expect(a, lessThan(b));
  });
''';
      expect(_silentOrderGuards('t', bad), hasLength(1));
    });

    test('확인한 앞쪽은 두고, 뒤쪽만 빠진 것도 둔다', () {
      // 뒤쪽이 -1이 되면 `a < -1`이 거짓이라 크게 깨진다 - 조용하지 않다.
      const ok = '''

  test('x', () {
    final a = src.indexOf('A');
    final b = src.indexOf('B');
    expect(a, greaterThan(-1));
    expect(a, lessThan(b));
    expect(b, greaterThan(a));
  });
''';
      expect(_silentOrderGuards('t', ok), isEmpty);
    });
  });
}
