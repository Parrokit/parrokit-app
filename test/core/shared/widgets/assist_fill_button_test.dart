// AI가 채워 주는 단추(정리 잡 반복 798). 2026-12-09에 사용자 요청으로 새로
// 그린 단추인데 이 파일을 바로 보는 테스트가 없었다 - 참·거짓 뒤집기에서
// 'NO TESTS'였다. 사용자가 고른 모양(같은 계열 그라데이션, 둥근 모서리,
// 키 40, 테마 글꼴 그대로, '예문 더 넣기'와 '예문 생성'이 같은 모양)과
// 부르는 쪽이 기대는 것(키는 FilledButton에, 채우는 중엔 도는 표시)을 묶는다.
//
// 실행: flutter test test/core/shared/widgets/assist_fill_button_test.dart
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/shared/theme/app_radius.dart';
import 'package:parrokit/core/shared/theme/app_theme.dart';
import 'package:parrokit/core/shared/widgets/assist_fill_button.dart';
import 'package:parrokit/core/shared/widgets/assist_icon.dart';

const _blue = [Color(0xFF5AA2FF), Color(0xFF0064FF)];
const _purple = [Color(0xFFA78BFA), Color(0xFF7C3AED)];

void main() {
  Future<void> pump(WidgetTester tester, Widget Function(BuildContext) b) =>
      tester.pumpWidget(MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(body: Center(child: Builder(builder: b))),
      ));

  ShapeDecoration decoration(WidgetTester tester) => tester
      .widget<DecoratedBox>(find
          .ancestor(
              of: find.byType(FilledButton),
              matching: find.byType(DecoratedBox))
          .first)
      .decoration as ShapeDecoration;

  List<Color>? gradient(WidgetTester tester) =>
      (decoration(tester).gradient as LinearGradient?)?.colors;

  testWidgets('키는 FilledButton에 붙고, 누르면 부른다', (tester) async {
    var taps = 0;
    await pump(
        tester,
        (c) => assistFillButton(c,
            key: const ValueKey('fill'),
            kind: AssistKind.meaning,
            label: '뜻·발음 채우기',
            onPressed: () => taps++));
    final button = tester.widget(find.byKey(const ValueKey('fill')));
    expect(button, isA<FilledButton>());
    await tester.tap(find.byKey(const ValueKey('fill')));
    expect(taps, 1);
    expect(find.text('뜻·발음 채우기'), findsOneWidget);
  });

  testWidgets('뜻·발음은 파랑, 예문은 보라 그라데이션이다', (tester) async {
    await pump(
        tester,
        (c) => assistFillButton(c,
            kind: AssistKind.meaning, label: '뜻', onPressed: () {}));
    expect(gradient(tester), _blue);

    await pump(
        tester,
        (c) => assistFillButton(c,
            kind: AssistKind.example, label: '예문', onPressed: () {}));
    expect(gradient(tester), _purple);
  });

  testWidgets('누를 수 없으면 그라데이션·그림자 없이 회색 바탕이다', (tester) async {
    await pump(
        tester,
        (c) => assistFillButton(c,
            kind: AssistKind.meaning, label: '뜻', onPressed: null));
    final d = decoration(tester);
    expect(d.gradient, isNull);
    expect(d.shadows, isNull);
    expect(
        d.color,
        Theme.of(tester.element(find.text('뜻')))
            .colorScheme
            .surfaceContainerHighest);
  });

  testWidgets('채우는 중이면 그림 대신 도는 표시를 보인다', (tester) async {
    await pump(
        tester,
        (c) => assistFillButton(c,
            kind: AssistKind.meaning, label: '뜻', onPressed: null, busy: true));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byType(AssistIcon), findsNothing);

    await pump(
        tester,
        (c) => assistFillButton(c,
            kind: AssistKind.meaning, label: '뜻', onPressed: () {}));
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byType(AssistIcon), findsOneWidget);
  });

  testWidgets('둥근 모서리(md), 키 40, 글꼴은 테마 그대로', (tester) async {
    await pump(
        tester,
        (c) => assistFillButton(c,
            kind: AssistKind.meaning, label: '뜻', onPressed: () {}));
    final shape = decoration(tester).shape as RoundedRectangleBorder;
    expect(shape.borderRadius, BorderRadius.circular(AppRadius.md));
    final style = tester.widget<FilledButton>(find.byType(FilledButton)).style!;
    expect(style.minimumSize?.resolve({}), const Size(0, assistButtonHeight));
    expect(assistButtonHeight, 40);
    expect(style.textStyle?.resolve({}), isNull, reason: '글꼴을 덮으면 다른 단추와 달라진다');
  });

  // 지금 동작(결함 후보, 반복 798에서 알았다): 단추는 40이지만 누르는 자리
  // 여백(materialTapTargetSize.padded, 아이폰·안드로이드 기본)이 붙어 48이 되고,
  // 바깥의 그라데이션 바탕이 그 48을 다 칠한다. 그래서 화면에 보이는 키는 48이다.
  // 40으로 보이게 하려면 바탕을 안쪽으로 옮기거나 여백을 줄여야 한다(모양이
  // 바뀌니 사용자가 정할 일).
  testWidgets('지금 동작: 아이폰에서 보이는 바탕 키는 48이다', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    await pump(
        tester,
        (c) => assistFillButton(c,
            kind: AssistKind.meaning, label: '뜻', onPressed: () {}));
    final box = find
        .ancestor(
            of: find.byType(FilledButton), matching: find.byType(DecoratedBox))
        .first;
    expect(tester.getSize(box).height, 48);
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets("'예문 더 넣기'는 '예문 생성'과 같은 모양이고 그림만 +다", (tester) async {
    await pump(
        tester,
        (c) => Column(mainAxisSize: MainAxisSize.min, children: [
              assistFillButton(c,
                  kind: AssistKind.example, label: '예문 생성', onPressed: () {}),
              assistAddButton(c,
                  kind: AssistKind.example, label: '예문 더 넣기', onPressed: () {}),
            ]));
    final boxes = tester
        .widgetList<DecoratedBox>(find.ancestor(
            of: find.byType(FilledButton), matching: find.byType(DecoratedBox)))
        .map((b) => b.decoration as ShapeDecoration)
        .where((d) => d.gradient != null)
        .toList();
    expect(boxes, hasLength(2));
    expect(boxes[0], boxes[1]);
    expect((boxes[1].gradient as LinearGradient).colors, _purple);
    expect(find.byIcon(Icons.add_rounded), findsOneWidget);
    expect(find.byType(AssistIcon), findsOneWidget, reason: '예문 생성 쪽만');
  });
}
