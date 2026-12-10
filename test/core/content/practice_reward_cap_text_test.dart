// 상한 글귀가 레벨을 본다(6차 반복 69).
//
// 서버는 하루 상한을 `300 + 20 × (레벨 - 1)`로, 최대 600까지 둔다(5차 566).
// 앱에도 같은 식(rewardDailyCapFor)이 있었지만 **부르는 곳이 없었다.** 그래서
// 화면에 보이는 단 하나의 상한 글귀가 늘 300을 말했다. 레벨 6인 사람은
// 400을 받고 나서 "오늘은 300개까지예요"를 보게 됐다. 지급은 맞고 글귀만
// 틀린 것이지만, 재화 숫자라 믿음이 깨진다.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/content/practice_reward.dart';

String read(String path) => File(path).readAsStringSync();

void main() {
  group('하루 상한 글귀', () {
    test('넘겨준 하루 상한으로 적는다', () {
      final message = practiceRewardCappedMessage(RewardCap.day, dailyCap: 480);
      expect(message, contains('480'));
      expect(message, isNot(contains('300')));
    });

    // 안 넘기면 전과 같다. 이 길로 부르는 자리가 남아 있어도 깨지지 않는다.
    test('안 넘기면 레벨 1의 값으로 적는다', () {
      expect(practiceRewardCappedMessage(RewardCap.day), contains('300'));
    });

    test('주·달 글귀는 하루 상한에 흔들리지 않는다', () {
      expect(practiceRewardCappedMessage(RewardCap.week, dailyCap: 600),
          contains('1,500'));
      expect(practiceRewardCappedMessage(RewardCap.month, dailyCap: 600),
          contains('5,000'));
    });

    test('limitFor는 하루만 바꾼다', () {
      expect(RewardCap.day.limitFor(dailyCap: 420), 420);
      expect(RewardCap.day.limitFor(), rewardDailyCap);
      expect(RewardCap.week.limitFor(dailyCap: 420), rewardWeeklyCap);
      expect(RewardCap.month.limitFor(dailyCap: 420), rewardMonthlyCap);
    });

    test('요약 한 줄도 같은 값을 쓴다', () {
      expect(practiceRewardCapSummaryFor(dailyCap: 500), contains('500'));
      expect(practiceRewardCapSummary, contains('300'));
    });
  });

  group('값이 화면까지 간다', () {
    test('RewardGrant가 하루 상한을 싣는다', () {
      expect(const RewardGrant(crackers: 10).dailyCap, isNull);
      expect(
          const RewardGrant(crackers: 10, dailyCap: 400).dailyCap, 400);
    });

    // 받아 오는 쪽이 레벨로 상한을 계산해 실어야 화면이 쓸 수 있다.
    test('보상을 받아 오는 쪽이 레벨 상한을 싣는다', () {
      final src = read('lib/core/state/practice_reward_grant.dart');
      expect(src, contains('dailyCap: rewardDailyCapFor(level)'));
    });

    // 실어 보내도 화면이 안 쓰면 그대로 300이 보인다.
    test('화면이 그 값을 글귀에 넘긴다', () {
      final src = read(
          'lib/features/collection/shell/presentation/widgets/word_collection_preview.dart');
      expect(src, contains('rewardDailyCap = grant.dailyCap'));
      expect(src, contains('dailyCap: rewardDailyCap'));
    });
  });

  // 앱과 서버가 다른 식을 쓰면, 글귀는 앱의 값을 적고 지급은 서버의 값으로
  // 끊긴다. 그러면 이 고침이 도리어 더 틀린 숫자를 보여 준다.
  group('서버와 같은 식인가', () {
    test('앱 식이 서버 상수와 맞는다', () {
      final server = read('functions/src/practiceReward.ts');
      expect(server, contains('REWARD_DAILY_CAP = 300'));
      expect(server, contains('REWARD_DAILY_CAP_MAX = 600'));
      expect(server, contains('REWARD_DAILY_CAP + 20 * (Math.max(1, safe) - 1)'));

      expect(rewardDailyCap, 300);
      expect(rewardDailyCapFor(1), 300);
      expect(rewardDailyCapFor(2), 320);
      expect(rewardDailyCapFor(6), 400);
      expect(rewardDailyCapFor(16), 600);
      expect(rewardDailyCapFor(99), 600, reason: '600에서 끊긴다');
      expect(rewardDailyCapFor(0), 300, reason: '1 아래로는 안 내려간다');
    });
  });
}
