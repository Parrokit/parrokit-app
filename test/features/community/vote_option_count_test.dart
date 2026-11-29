// 투표 항목 수를 한 곳에서만 적는지(6차 반복 86).
//
// 최소 2와 최대 5가 화면과 검사에 **따로** 적혀 있었다.
//
// - 최소: 막는 검사(`optionCount < 2`), 글귀('2개 이상'), 화면의 '항목 빼기'
//   단추(`length > 2`) — 세 자리
// - 최대: `maxVoteOptions`는 더하기를 막는 자리(84줄)에서 쓰는데, **단추를
//   보일지 말지는 `length < 5`로 손으로 적었다**
//
// 어긋나면 이렇게 된다.
// - 최대를 내리면 단추는 그대로 보이고 **눌렀을 때야 '너무 많아요'가 뜬다**
// - 최대를 올리면 단추가 먼저 사라져 **늘어난 한도까지 넣을 수 없다**
// - 최소를 올리면 '3개 이상'이라 적어 두고 2개까지 뺄 수 있다
//
// 실행: flutter test test/features/community/vote_option_count_test.dart
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/features/community/shared/presentation/write_blocked_reason.dart';

void main() {
  late String screen;

  setUp(() {
    screen = File('lib/features/community/vote/presentation/vote_write_screen.dart')
        .readAsStringSync();
  });

  test('글귀가 최소 수에서 나온다', () {
    expect(writeNeedsTwoOptionsMessage, contains('$minVoteOptions개 이상'));
    // 지금 값으로는 글자가 그대로여야 한다(있던 시험이 이 글을 본다).
    expect(writeNeedsTwoOptionsMessage, '항목을 2개 이상 적어 주세요.');
  });

  test('막는 검사가 최소 수를 본다', () {
    final full =
        File('lib/features/community/shared/presentation/write_blocked_reason.dart')
            .readAsStringSync();
    // 주석을 걷어 내고 본다. 그 파일의 주석이 옛 모양('optionCount < 2')을
    // 적어 두고 있어서, 그대로 찾으면 늘 걸린다(이 시험을 쓰며 겪었다).
    final source = full
        .split('\n')
        .where((line) => !line.trimLeft().startsWith('//'))
        .join('\n');
    expect(source, contains('optionCount < minVoteOptions'));
    expect(source, isNot(contains('optionCount < 2')));

    // 값으로도 본다. 최소 미만이면 막고, 최소면 통과한다.
    String? reason(int count) => writeBlockedReason(
          hasTitle: true,
          hasContent: true,
          optionCount: count,
          filledOptionCount: count,
        );
    expect(reason(minVoteOptions - 1), writeNeedsTwoOptionsMessage);
    expect(reason(minVoteOptions), isNull);
  });

  test('화면이 두 상수를 본다', () {
    expect(screen, contains('_optionControllers.length > minVoteOptions'));
    expect(screen, contains('_optionControllers.length < maxVoteOptions'));
    expect(screen, contains('_optionControllers.length >= maxVoteOptions'));
  });

  test('화면에 손으로 적은 항목 수가 없다', () {
    final live = screen
        .split('\n')
        .where((line) => !line.trimLeft().startsWith('//'))
        .join('\n');
    for (final bad in [
      '_optionControllers.length > 2',
      '_optionControllers.length < 5',
      '_optionControllers.length >= 5',
    ]) {
      expect(live, isNot(contains(bad)), reason: bad);
    }
  });
}
