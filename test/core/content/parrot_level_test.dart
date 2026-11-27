// 레벨별 하루 상한(5차 566, 사용자 요청).
//
// 하루 상한만 레벨로 늘리고 주·달 상한은 그대로 둬서 한 달 총량은 움직이지
// 않는다.
//
// 레벨 보따리 표와 '받은 데까지 적어 두기'는 서버로 옮겼다
// (functions/src/levelReward.ts). 앱에 남아 있던 옛 표(parrot_level.dart)는
// 아무도 쓰지 않아 지웠고, 그것만 보던 테스트도 같이 지웠다.

import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/content/practice_reward.dart';

void main() {
  group('하루 상한', () {
    test('레벨이 오르면 하루 상한만 늘어난다', () {
      expect(rewardDailyCapFor(1), rewardDailyCap);
      expect(rewardDailyCapFor(5), 380);
      expect(rewardDailyCapFor(16), 600);
    });

    test('600에서 멈춘다', () {
      expect(rewardDailyCapFor(30), 600);
      expect(rewardDailyCapFor(100), 600);
    });

    // 한 달 총량이 움직이면 패롯 1 = 크래커 1,000이라 그대로 돈이 된다.
    test('주·달 상한은 그대로다', () {
      expect(rewardWeeklyCap, 1500);
      expect(rewardMonthlyCap, 5000);
    });

    test('하루 상한을 올려도 주 상한이 먼저 막는다', () {
      const ledger = RewardLedger(day: 0, week: 1500, month: 2000);
      expect(ledger.allowanceOf(dailyCap: 600), 0);
    });
  });
}
