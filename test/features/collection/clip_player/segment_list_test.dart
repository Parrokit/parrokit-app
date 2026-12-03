// 클립 플레이어 아래의 구간 목록(정리 잡 반복 390).
//
// 자막 구간을 눌러 그 구간부터 듣는 자리다. 화면 테스트가 없었다. 틀리면
// 누른 줄과 다른 구간이 재생되거나, 지금 나오는 구간이 아닌 줄이 강조된다.
//
// 실행: flutter test test/features/collection/clip_player/segment_list_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:parrokit/core/shared/theme/app_theme.dart';
import 'package:parrokit/data/local/app_database.dart';
import 'package:parrokit/features/collection/clip/player/presentation/clip_time_format.dart';
import 'package:parrokit/features/collection/clip/player/presentation/widgets/segment_list.dart';

const _segments = [
  Segment(
      id: 11,
      clipId: 1,
      startMs: 0,
      endMs: 3000,
      original: 'Good morning.',
      pron: '굿 모닝',
      trans: '좋은 아침이에요.'),
  // 발음·해석을 안 적은 구간.
  Segment(
      id: 12,
      clipId: 1,
      startMs: 3000,
      endMs: 7500,
      original: 'How are you?',
      pron: '  ',
      trans: ''),
  // 2초보다 짧은 구간.
  Segment(
      id: 13,
      clipId: 1,
      startMs: 7500,
      endMs: 8900,
      original: 'Fine.',
      pron: '',
      trans: '좋아요.'),
];

void main() {
  Future<List<int>> open(WidgetTester tester,
      {List<Segment> segments = _segments, int current = 0}) async {
    final tapped = <int>[];
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(
        body: SegmentList(
          segments: segments,
          currentIndex: current,
          onTapItem: tapped.add,
        ),
      ),
    ));
    return tapped;
  }

  /// 그 원문이 든 줄.
  Finder row(String original) => find.widgetWithText(ListTile, original);

  /// 줄의 재생 표시 색(강조되지 않은 줄은 투명).
  Color? arrowColor(WidgetTester tester, String original) => tester
      .widget<Icon>(find.descendant(
          of: row(original), matching: find.byIcon(Icons.play_arrow_rounded)))
      .color;

  testWidgets('구간마다 번호·시각·원문이 보이고, 발음·해석은 적은 것만 보인다', (tester) async {
    await open(tester);

    expect(find.byType(ListTile), findsNWidgets(3));
    for (var i = 0; i < _segments.length; i++) {
      final s = _segments[i];
      expect(
          find.descendant(
              of: row(s.original),
              matching: find
                  .text('#${i + 1}  ${segmentRangeLabel(s.startMs, s.endMs)}')),
          findsOneWidget);
    }
    // 2초보다 짧은 구간은 0.1초까지 적는다.
    expect(segmentRangeLabel(7500, 8900), contains('.'));

    expect(find.text('굿 모닝'), findsOneWidget);
    expect(find.text('좋은 아침이에요.'), findsOneWidget);
    expect(find.text('좋아요.'), findsOneWidget);
    // 빈 줄은 자리도 차지하지 않는다: 줄 안의 글은 칩과 원문뿐이다.
    expect(
        find.descendant(of: row('How are you?'), matching: find.byType(Text)),
        findsNWidgets(2));
    expect(find.descendant(of: row('Fine.'), matching: find.byType(Text)),
        findsNWidgets(3));
  });

  testWidgets('지금 나오는 구간만 강조된다', (tester) async {
    await open(tester, current: 1);
    final primary =
        Theme.of(tester.element(find.byType(SegmentList))).colorScheme.primary;

    expect(arrowColor(tester, 'How are you?'), primary);
    expect(arrowColor(tester, 'Good morning.'), Colors.transparent);
    expect(arrowColor(tester, 'Fine.'), Colors.transparent);

    Color? chipColor(int number) =>
        tester.widget<Text>(find.textContaining('#$number  ')).style?.color;
    expect(chipColor(2), primary);
    expect(chipColor(1), isNot(primary));
    expect(chipColor(3), isNot(primary));
  });

  testWidgets('구간 밖 번호면 어느 줄도 강조되지 않는다', (tester) async {
    await open(tester, current: -1);

    for (final s in _segments) {
      expect(arrowColor(tester, s.original), Colors.transparent);
    }
  });

  for (var i = 0; i < _segments.length; i++) {
    testWidgets('${i + 1}째 구간을 누르면 그 구간 번호($i)를 알린다', (tester) async {
      final tapped = await open(tester, current: (i + 1) % _segments.length);
      await tester.tap(find.text(_segments[i].original));

      expect(tapped, [i]);
    });
  }

  testWidgets('지금 나오는 구간을 눌러도 알린다(처음부터 다시 듣기)', (tester) async {
    final tapped = await open(tester, current: 2);
    await tester.tap(find.text('Fine.'));

    expect(tapped, [2]);
  });

  testWidgets('구간이 없으면 줄이 없다', (tester) async {
    await open(tester, segments: const []);

    expect(find.byType(ListTile), findsNothing);
  });
}
