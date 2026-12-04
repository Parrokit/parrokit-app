import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/shared/theme/app_theme.dart';
import 'package:parrokit/core/shared/theme/app_tokens.dart';
import 'package:parrokit/core/shared/widgets/app_segmented_tabs.dart';

void main() {
  testWidgets('좁은 화면에서 다섯 칸이어도 글자가 두 줄로 꺾이지 않는다', (tester) async {
    // 375pt 폰에서 좌우 여백을 뺀 너비.
    tester.view.physicalSize = const Size(375, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    // 예전 질문 필터 이름(가장 긴 경우)으로 본다.
    const labels = ['전체', '채택 완료', '답변 대기중', '화제의 질문', '오래된 질문'];
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: AppSegmentedTabs(
              selectedIndex: 2,
              onChanged: (_) {},
              segments: [for (final l in labels) AppSegment(label: l)],
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    final oneLine = tester.getSize(find.text('전체')).height;
    for (final label in labels) {
      // 두 줄이 되면 높이가 한 줄짜리의 두 배 가까이 된다.
      expect(tester.getSize(find.text(label)).height, oneLine,
          reason: '$label 이 한 줄이어야 한다');
    }
  });
  // 보관함 위 탭(문장·단어·클립)이 쓰는 모양들(정리 잡 반복 503). 위 테스트
  // 말고는 없었다: 손가락을 따라가는 표시, 아이콘을 글 위에 쌓기, 자물쇠 칸.
  group('보관함 위 탭이 쓰는 모양', () {
    const width = 300.0;
    const segments = [
      AppSegment(label: '문장', icon: Icons.format_quote_rounded),
      AppSegment(label: '단어', icon: Icons.spellcheck_rounded),
      AppSegment(label: '클립', icon: Icons.movie_rounded),
    ];

    Future<List<int>> pump(WidgetTester tester,
        {int selected = 0,
        double? position,
        bool stacked = false,
        List<AppSegment> segs = segments}) async {
      final taps = <int>[];
      await tester.pumpWidget(MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: width,
              child: AppSegmentedTabs(
                selectedIndex: selected,
                position: position,
                stacked: stacked,
                onChanged: taps.add,
                segments: segs,
              ),
            ),
          ),
        ),
      ));
      return taps;
    }

    /// 표시(움직이는 흰 카드)의 왼쪽 끝. 트랙 안쪽 기준.
    double indicatorLeft(WidgetTester tester) {
      final box = find
          .descendant(
              of: find.byType(Stack), matching: find.byType(DecoratedBox))
          .first;
      final stack = find.ancestor(of: box, matching: find.byType(Stack)).first;
      return tester.getTopLeft(box).dx - tester.getTopLeft(stack).dx;
    }

    double cell(WidgetTester tester) =>
        tester.getSize(find.byType(Stack).first).width / 3;

    testWidgets('위치를 주면 표시가 그 자리에 바로 있다(끌 때 손가락을 따라간다)', (tester) async {
      await pump(tester, position: 1.5);
      expect(find.byType(AnimatedPositioned), findsNothing);
      expect(indicatorLeft(tester), closeTo(1.5 * cell(tester), 0.01));
      // 칸 밖으로 넘어가지 않는다
      await pump(tester, position: 7);
      expect(indicatorLeft(tester), closeTo(2 * cell(tester), 0.01));
      await pump(tester, position: -1);
      expect(indicatorLeft(tester), closeTo(0, 0.01));
    });

    testWidgets('위치가 없으면 고른 칸으로 미끄러져 간다', (tester) async {
      await pump(tester, selected: 0);
      expect(find.byType(AnimatedPositioned), findsOneWidget);
      expect(indicatorLeft(tester), closeTo(0, 0.01));
      await pump(tester, selected: 2);
      await tester.pump(const Duration(milliseconds: 120));
      final mid = indicatorLeft(tester);
      expect(mid, greaterThan(0));
      expect(mid, lessThan(2 * cell(tester)));
      await tester.pumpAndSettle();
      expect(indicatorLeft(tester), closeTo(2 * cell(tester), 0.01));
    });

    testWidgets('쌓으면 아이콘이 글 위에, 아니면 글 왼쪽에', (tester) async {
      await pump(tester, stacked: true);
      final icon = tester.getCenter(find.byIcon(Icons.spellcheck_rounded));
      final label = tester.getCenter(find.text('단어'));
      expect(icon.dy, lessThan(label.dy));
      expect(icon.dx, closeTo(label.dx, 1));

      await pump(tester);
      final icon2 = tester.getCenter(find.byIcon(Icons.spellcheck_rounded));
      final label2 = tester.getCenter(find.text('단어'));
      expect(icon2.dx, lessThan(label2.dx));
      expect(icon2.dy, closeTo(label2.dy, 1));
    });

    testWidgets('칸을 누르면 그 번호를 알리고, 고른 칸만 진한 글씨', (tester) async {
      final taps = await pump(tester, selected: 1);
      await tester.tap(find.text('클립'));
      await tester.tap(find.text('문장'));
      expect(taps, [2, 0]);
      final tokens = tester.element(find.byType(AppSegmentedTabs)).tokens;
      Color? color(String t) => tester.widget<Text>(find.text(t)).style?.color;
      expect(color('단어'), tokens.textPrimary);
      expect(color('문장'), tokens.textSecondary);
    });

    // 앱에서 locked: true를 주는 곳은 지금 없다(반복 503 노트). 모양만 묶는다.
    for (final stacked in [false, true]) {
      testWidgets('자물쇠 칸은 옅게 그리고 자물쇠를 단다(쌓기 $stacked)', (tester) async {
        final taps = await pump(tester, stacked: stacked, segs: const [
          AppSegment(label: '열림', icon: Icons.lock_open),
          AppSegment(label: '잠김', icon: Icons.star, locked: true),
        ]);
        expect(find.byIcon(Icons.lock_rounded), findsOneWidget);
        final tokens = tester.element(find.byType(AppSegmentedTabs)).tokens;
        expect(tester.widget<Text>(find.text('잠김')).style?.color,
            tokens.textDisabled);
        expect(tester.widget<Icon>(find.byIcon(Icons.lock_rounded)).color,
            tokens.textDisabled);
        // 눌리기는 한다. 무엇을 할지는 부른 쪽이 정한다.
        await tester.tap(find.text('잠김'));
        expect(taps, [1]);
      });
    }
  });
}
