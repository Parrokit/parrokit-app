// 축하 덮개가 뜨면 자라고, 3초 뒤 스스로 닫힌다(정리 잡 반복 764, 부정 빼기).
// 첫 그림 뒤에 붙어 있을 때만 애니메이션을 시작한다(`if (!mounted) return`).
// 이 갈래가 뒤집히면 붙어 있을 때 오히려 시작하지 않아, 덮개가 투명한 채로
// 남고 닫히지도 않는다.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/shared/widgets/reward_celebration.dart';

Widget _app({bool disableAnimations = false}) => MaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(disableAnimations: disableAnimations),
        child: child!,
      ),
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => showRewardCelebration(context, amount: 7),
            child: const Text('열기'),
          ),
        ),
      ),
    );

double _opacity(WidgetTester tester) => tester
    .widget<FadeTransition>(find
        .descendant(
            of: find.byKey(const ValueKey('reward-celebration')),
            matching: find.byType(FadeTransition))
        .first)
    .opacity
    .value;

void main() {
  testWidgets('뜨면 끝까지 자라고, 머무는 시간이 지나면 닫힌다', (tester) async {
    await tester.pumpWidget(_app());
    await tester.tap(find.text('열기'));
    await tester.pump();
    // 애니메이션은 시작을 건 다음 그림부터 시간을 센다.
    await tester.pump(const Duration(milliseconds: 16));
    await tester.pump(const Duration(milliseconds: 600));
    expect(_opacity(tester), 1.0);

    await tester.pump(rewardCelebrationStay);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('reward-celebration')), findsNothing);
  });

  testWidgets('애니메이션을 끈 기기에서는 처음부터 다 자란 모습이다', (tester) async {
    await tester.pumpWidget(_app(disableAnimations: true));
    await tester.tap(find.text('열기'));
    await tester.pump();
    // 한 그림(16ms)만 지나도 다 자라 있다. 애니메이션이면 520ms가 걸린다.
    await tester.pump(const Duration(milliseconds: 16));
    expect(_opacity(tester), 1.0);

    await tester.pump(rewardCelebrationStay);
    await tester.pumpAndSettle();
  });
}
