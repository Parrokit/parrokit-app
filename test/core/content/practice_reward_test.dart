// 연습 보상의 뽑기 표·상한·기댓값(5차 505, 사용자와 정함).
//
// 기기 장부로 상한을 지키던 PracticeRewardStore는 아무도 쓰지 않아 지웠고,
// 그것만 보던 테스트도 같이 지웠다. 뽑기와 상한은 서버가 한다
// (functions/src/practiceReward.ts).

import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/content/practice_reward.dart';

void main() {
  group('뽑기 표', () {
    test('액수가 클수록 확률이 낮다', () {
      for (var i = 1; i < rewardTiers.length; i++) {
        expect(rewardTiers[i].crackers, greaterThan(rewardTiers[i - 1].crackers),
            reason: '액수는 오름차순이어야 읽기 쉽다');
        expect(rewardTiers[i].weight, lessThan(rewardTiers[i - 1].weight),
            reason: '${rewardTiers[i].crackers}개가 더 흔하면 안 된다');
      }
    });

    test('액수와 상한은 모두 단위의 배수다', () {
      for (final tier in rewardTiers) {
        expect(tier.crackers % rewardUnit, 0);
      }
      for (final cap in RewardCap.values) {
        expect(cap.limit % rewardUnit, 0, reason: '기댓값 계산이 이 단위로 돈다');
      }
    });

    test('무게의 합이 1,000이라 그대로 확률로 읽는다', () {
      expect(rewardTotalWeight, 1000);
    });

    test('한 번 평균은 31.8 크래커다', () {
      expect(rewardRollExpected, closeTo(31.8, 0.05));
    });

    test('뽑은 액수는 언제나 표 안에 있다', () {
      final amounts = {for (final t in rewardTiers) t.crackers};
      final random = Random(1234);
      for (var i = 0; i < 2000; i++) {
        expect(amounts, contains(rollRewardCrackers(random)));
      }
    });

    test('가장 큰 액수는 1,000이다', () {
      expect(rewardMaxCrackers, 1000);
    });
  });

  group('상한', () {
    test('상한은 하루 < 한 주 < 한 달이다', () {
      expect(rewardDailyCap, lessThan(rewardWeeklyCap));
      expect(rewardWeeklyCap, lessThan(rewardMonthlyCap));
    });
  });

  group('기댓값', () {
    test('하루 한 번이면 상한이 거의 안 걸려 한 번 평균에 가깝다', () {
      final f = rewardForecast(rollsPerDay: 1);
      expect(f.perPracticeDay, closeTo(30.4, 0.5));
      expect(f.perPracticeDay, lessThan(rewardRollExpected),
          reason: '1,000을 뽑아도 하루 상한이 300이라 조금 깎인다');
    });

    test('많이 연습하면 상한에서 멈춘다', () {
      final heavy = rewardForecast(rollsPerDay: 50);
      expect(heavy.perPracticeDay, closeTo(rewardDailyCap.toDouble(), 0.5));
      expect(heavy.perWeek, closeTo(rewardWeeklyCap.toDouble(), 1));
      expect(heavy.perMonth, closeTo(rewardMonthlyCap.toDouble(), 1));
      expect(heavy.parrotsPerMonth, closeTo(5, 0.01));
    });

    test('연습을 더 하면 기댓값은 줄지 않는다', () {
      var previous = 0.0;
      for (final rolls in [1, 2, 3, 5, 10, 20]) {
        final f = rewardForecast(rollsPerDay: rolls);
        expect(f.perMonth, greaterThanOrEqualTo(previous));
        previous = f.perMonth;
      }
    });

    test('연습하는 날이 적으면 한 주 기댓값도 작다', () {
      final all = rewardForecast(rollsPerDay: 3, daysPerWeek: 7);
      final some = rewardForecast(rollsPerDay: 3, daysPerWeek: 3);
      expect(some.perWeek, lessThan(all.perWeek));
      expect(some.perPracticeDay, closeTo(all.perPracticeDay, 0.01),
          reason: '연습한 날 하루치는 날수와 무관하다');
    });

    test('분포의 확률 합은 1이다', () {
      final dist = rewardDayDistribution(10);
      expect(dist.fold<double>(0, (a, b) => a + b), closeTo(1, 1e-9));
    });
  });

  group('글귀', () {
    test('알림 글귀는 받을 수를 미리 말하지 않는다', () {
      // 예약 알림은 며칠 전에 깔아 두므로 그날 뽑을 수를 모른다.
      for (final tier in rewardTiers) {
        if (tier.crackers == rewardMaxCrackers) continue;
        expect(practiceRewardInvite.contains('${tier.crackers}'), isFalse,
            reason: '${tier.crackers}를 약속하면 사실이 아닐 수 있다');
      }
      expect(practiceRewardInvite, contains('1,000'));
      expect(practiceRewardInvite, contains('많게는'));
    });

    // 전에는 기기 장부 테스트 안에서 같이 봤다. 화면이 쓰는 글귀라 남긴다.
    test('상한에 걸리면 어느 기간인지 말한다', () {
      expect(practiceRewardCappedMessage(RewardCap.day), contains('오늘'));
    });

    test('받은 뒤에는 수를 적는다', () {
      expect(practiceRewardEarned(30), '크래커 +30');
      expect(practiceRewardEarned(1000), '크래커 +1,000');
    });

    test('쉼표는 1,000 단위로 넣는다', () {
      expect(rewardCrackerCount(10), '10');
      expect(rewardCrackerCount(300), '300');
      expect(rewardCrackerCount(1000), '1,000');
      expect(rewardCrackerCount(5000), '5,000');
    });

    // 0에는 빼기 표시가 없다(정리 잡 반복 939). `crackers < 0`을 `<= 0`으로 바꿔도
    // 통과했다 - 바뀌면 **상한이 0인 안내가 '-0개까지예요'로 보인다.**
    test('0은 그냥 0, 음수만 빼기 표시', () {
      expect(rewardCrackerCount(0), '0');
      expect(rewardCrackerCount(-1200), '-1,200');
    });

    test('상한 안내는 세 기간을 모두 말한다', () {
      expect(practiceRewardCapSummary, contains('300'));
      expect(practiceRewardCapSummary, contains('1,500'));
      expect(practiceRewardCapSummary, contains('5,000'));
    });
  });
}
