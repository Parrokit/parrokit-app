// 가드는 **범위로** 보고, 한번 넓힌 것은 다시 좁아지지 않는다
// (정리 잡 반복 136).
//
// 이 차수에서 같은 일이 **다섯 번** 있었다: 테스트가 lib 파일을 이름으로
// 적어 두고 **그 목록만** 보다가, 목록 밖에 있던 것을 놓쳤다.
//
// | 반복 | 가드 | 놓친 것 |
// | --- | --- | --- |
// | 122 | 크기 적는 함수 | 사본 둘(5차가 '모았다'고 적어 둔 뒤에도) |
// | 129 | 서버 기다림 | 목소리 목록의 15초(그 공용 값을 만들게 한 결함) |
// | 131 | 화면 말투 | `'환영합니다! 🎉'` |
// | 133 | 예외 글 | 보여 줄지 가리는 판단이 둘, 규칙이 다르다 |
// | 135 | 한도 조회 | 받아 쓰는 자리 다섯째 |
//
// 그래서 **넓힌 가드가 다시 목록만 보게 되는 것**을 여기서 막는다.
// `Directory('lib')`로 훑는지만 본다 — 무엇을 보는지는 각 가드가 안다.
//
// 실행: flutter test test/qa/guard_scope_test.dart
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// 그 테스트가 `lib/` 전체를 훑나.
bool _scansLib(String path) =>
    File(path).readAsStringSync().contains("Directory('lib')");

/// lib 파일을 이름으로 둘 이상 적어 둔 테스트.
List<String> _listingTests() {
  final pattern = RegExp(r"'(lib/[A-Za-z0-9_./-]+\.dart)'");
  final found = <String>[];
  for (final entity in Directory('test').listSync(recursive: true)) {
    if (entity is! File || !entity.path.endsWith('.dart')) continue;
    final paths = pattern.allMatches(entity.readAsStringSync())
        .map((m) => m.group(1))
        .toSet();
    if (paths.length >= 2) found.add(entity.path);
  }
  return found;
}

void main() {
  // 넓혀 둔 가드들. **다시 좁아지면 여기서 깨진다.**
  const widened = {
    // 소리 내는 파일이 AudioFocus를 거치는지(이 차수가 베낀 본보기).
    'test/core/audio_focus_guard_test.dart',
    // 크기를 적는 함수가 한 곳인지(반복 122).
    'test/qa/byte_format_test.dart',
    // 서버 기다림을 공용 값에서 꺼내는지(반복 129).
    'test/qa/remote_call_timeout_test.dart',
    // 화면 말투(반복 131).
    'test/features/community/empty_state_tone_test.dart',
    // 저장 위치를 부르는 말(반복 132).
    'test/features/collection/storage_place_name_test.dart',
    // 예외 글을 보여 줄지 가리는 판단이 둘뿐인지(반복 133).
    'test/qa/shown_exception_rule_test.dart',
    // 크래커를 더하는 길(반복 134).
    'test/core/content/practice_reward_wiring_test.dart',
    // 한도 조회를 받아 쓰는지(반복 135).
    'test/core/content/assist_usage_cache_test.dart',
    // 날짜를 손으로 조립하지 않는지(처음부터 범위로 봤다).
    'test/core/calendar_date_label_test.dart',
  };

  test('넓혀 둔 가드가 아직 lib 전체를 훑는다', () {
    final narrowed = widened.where((path) => !_scansLib(path)).toList()..sort();
    expect(narrowed, isEmpty,
        reason: '가드가 다시 목록만 보게 됐다. 이 차수에 다섯 번 놓친 까닭이다:\n'
            '${narrowed.join('\n')}');
  });

  test('넓혀 둔 가드 파일이 실제로 있다', () {
    for (final path in widened) {
      expect(File(path).existsSync(), isTrue, reason: path);
    }
  });

  // 이 수는 '얼마나 많은 가드가 범위로 보나'다. 줄면 누군가 범위를 걷어낸
  // 것이고, 늘면 좋은 일이다(그때 이 수를 올린다).
  test('범위로 보는 가드가 서른 개 이상이다', () {
    final scanning = _listingTests().where(_scansLib).length;
    expect(scanning, greaterThanOrEqualTo(30),
        reason: 'lib 전체를 훑는 가드가 줄었다');
  });

  // 목록만 보는 가드가 아직 많다. 그 수를 적어 두어 **다음에 어디를 넓힐지**
  // 알게 한다(반복 136에서 91개였다). 늘어나는 것은 막지 않는다 — 새 가드는
  // 으레 목록으로 시작한다.
  test('목록만 보는 가드의 수를 적어 둔다', () {
    final listOnly = _listingTests().where((p) => !_scansLib(p)).length;
    expect(listOnly, lessThanOrEqualTo(100),
        reason: '목록만 보는 가드가 백 개를 넘었다. 범위로 보는 쪽으로 옮긴다');
  });
}
