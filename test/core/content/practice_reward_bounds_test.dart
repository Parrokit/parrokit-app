// 연습 보상 뽑기·기댓값의 경계값(정리 잡 반복 758, 경계 변이 훑기 다음 후보).
// - 앱의 뽑기는 서버(functions/src/practiceReward.ts의 rollCrackers)와 같은
//   경계를 쓴다: 굴린 수가 누적 무게 **미만**이면 그 칸. 무게가 600이면
//   0~599가 10크래커, 600부터 30크래커다.
// - 한 주에 하루만 연습하면 한 주 기댓값은 그 하루치와 같고, 0일이면 0이다.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/content/practice_reward.dart';

class _FixedRandom implements Random {
  _FixedRandom(this.value);
  final int value;

  @override
  int nextInt(int max) => value;

  @override
  double nextDouble() => throw UnimplementedError();

  @override
  bool nextBool() => throw UnimplementedError();
}

void main() {
  test('누적 무게의 경계에서 다음 칸으로 넘어간다(서버와 같은 경계)', () {
    int roll(int r) => rollRewardCrackers(_FixedRandom(r));
    expect(roll(0), 10);
    expect(roll(599), 10);
    expect(roll(600), 30);
    expect(roll(879), 30);
    expect(roll(880), 100);
    expect(roll(979), 100);
    expect(roll(980), 300);
    expect(roll(997), 300);
    expect(roll(998), 1000);
    expect(roll(999), 1000);
  });

  test('한 주에 하루만 연습하면 한 주 기댓값은 하루치와 같다', () {
    final one = rewardForecast(rollsPerDay: 3, daysPerWeek: 1);
    expect(one.perWeek, closeTo(one.perPracticeDay, 1e-9));
    // 한 주에 많아야 하루 상한(300)이라 달 상한(5,000)에 닿지 않는다.
    expect(one.perMonth, closeTo(one.perWeek * 4, 1e-9));
  });

  test('연습하는 날이 없으면 한 주·한 달 기댓값은 0이다', () {
    final none = rewardForecast(rollsPerDay: 3, daysPerWeek: 0);
    expect(none.perWeek, 0);
    expect(none.perMonth, 0);
  });
}
