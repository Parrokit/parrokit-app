// 저장 막대에 칸이 너무 많을 때 나누기(정리 잡 반복 539).
//
// 보통 나누기(비율·최소 몫·빈 칸)는 `storage_segment_bar_test`가 본다. 남은
// 것: 칸마다 최소 몫을 주면 전체를 넘거나 꽉 차면 비율을 버리고 **똑같이**
// 나눈다. 한 칸이 1보다 작아지면 1로 둔다(0이면 그 칸이 안 보인다). 0인
// 칸은 그대로 0이다.
//
// 실행: flutter test test/features/collection/storage_segment_flex_crowded_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/features/collection/shared/storage_segment_bar.dart';

void main() {
  test('최소 몫으로 꽉 차면(40칸 × 25 = 1000) 크기와 상관없이 똑같이', () {
    final values = [for (var i = 0; i < 40; i++) i == 0 ? 1000000 : 1];
    final flex = storageSegmentFlex(values);
    expect(flex.toSet(), {25});
  });

  test('한 칸 모자라면(39칸) 똑같이 나누지 않고 비율대로, 작은 칸은 최소 몫', () {
    final values = [for (var i = 0; i < 39; i++) i == 0 ? 1000000 : 1];
    final flex = storageSegmentFlex(values);
    expect(flex.skip(1).toSet(), {storageSegmentMinShare});
    expect(flex.first, greaterThan(storageSegmentMinShare));
  });

  test('똑같이 나눌 때 0인 칸은 0으로 둔다', () {
    final flex =
        storageSegmentFlex([5, 0, 5, 0, 5], resolution: 10, minShare: 5);
    expect(flex, [3, 0, 3, 0, 3]);
  });

  test('한 칸이 1보다 작아지면 1로 둔다(안 보이는 칸이 없게)', () {
    final flex =
        storageSegmentFlex([1, 1, 1, 1, 1], resolution: 2, minShare: 1);
    expect(flex, [1, 1, 1, 1, 1]);
  });

  // 칸 수 × 최소 몫이 딱 해상도와 같을 때(정리 잡 반복 613). `>=`를 `>`로
  // 바꿔도 다 통과했다 - 대개는 비례로 나눠도 모두 최소 몫으로 떨어져 같지만,
  // 반올림이 남으면 합이 해상도를 넘는다(`[3, 1]`·10·5이면 `[6, 5]`, 합 11).
  test('칸 수 × 최소 몫이 딱 해상도면 똑같이 나누고 합이 넘치지 않는다', () {
    final flex = storageSegmentFlex([3, 1], resolution: 10, minShare: 5);
    expect(flex, [5, 5]);
    expect(flex.reduce((a, b) => a + b), 10);
  });
}
