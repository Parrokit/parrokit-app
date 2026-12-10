// 학습하기 화면의 방법 고르기·시작·영상 찾기 줄(정리 잡 반복 512).
//
// `applyStudyMode`와 탭 요청은 `learning_hub_test`가 본다. 남은 것은 화면:
// 방법 카드를 누르면 그 방법이 골라지고 단추·안내 글이 바뀐다. 시작하면
// 고른 방법을 적용하고 보관함의 **클립 탭**을 연다. '쇼츠로 발견하기'는
// 쇼츠로, '클립으로 보기'는 클립 탭으로. 좁은 화면·큰 글자면 카드를 세로로
// 쌓는다.
//
// 실행: flutter test test/features/home/learning_hub_actions_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:parrokit/core/app/config/app_config.dart';
import 'package:parrokit/core/app/router/app_routes.dart';
import 'package:parrokit/core/shared/theme/app_theme.dart';
import 'package:parrokit/features/collection/shell/presentation/collection_shell_screen.dart';
import 'package:parrokit/features/home/dashboard/presentation/learning_hub_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AppConfig.libraryTab = CollectionShellScreen.wordTab;
    CollectionShellScreen.requestedTab.value = null;
  });

  Future<void> pump(WidgetTester tester,
      {Size size = const Size(440, 1400), double textScale = 1}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = GoRouter(routes: [
      GoRoute(path: '/', builder: (_, __) => const LearningHubScreen()),
      GoRoute(
          path: AppRoutes.collectionPath,
          builder: (_, __) => const Scaffold(body: Text('보관함'))),
      GoRoute(
          path: AppRoutes.explorePath,
          builder: (_, __) => const Scaffold(body: Text('쇼츠'))),
    ]);
    addTearDown(router.dispose);
    await tester.pumpWidget(MediaQuery(
      data:
          MediaQueryData(size: size, textScaler: TextScaler.linear(textScale)),
      child: MaterialApp.router(theme: AppTheme.light, routerConfig: router),
    ));
    await tester.pump();
  }

  Finder card(String title) =>
      find.ancestor(of: find.text(title), matching: find.byType(InkWell)).first;

  /// 카드 둘레의 Semantics(골랐는지 알리는 것). 가장 가까운 것은 InkWell이
  /// 단 것이라 selected를 가진 것을 고른다.
  bool selected(WidgetTester tester, String title) => tester
      .widgetList<Semantics>(
          find.ancestor(of: find.text(title), matching: find.byType(Semantics)))
      .firstWhere((s) => s.properties.selected != null)
      .properties
      .selected!;

  testWidgets('처음은 따라 말하기, 반복 듣기를 누르면 그것이 골라지고 단추·안내가 바뀐다', (tester) async {
    await pump(tester);
    expect(selected(tester, '따라 말하기'), isTrue);
    expect(selected(tester, '반복 듣기'), isFalse);
    expect(find.text('따라 말할 영상 고르기'), findsOneWidget);
    expect(find.textContaining('자막 한 줄마다 멈춰'), findsOneWidget);

    await tester.tap(card('반복 듣기'));
    await tester.pump();
    expect(selected(tester, '따라 말하기'), isFalse);
    expect(selected(tester, '반복 듣기'), isTrue);
    expect(find.text('반복해서 들을 영상 고르기'), findsOneWidget);
    expect(find.textContaining('한 구간을 계속 반복'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
  });

  testWidgets('시작하면 고른 방법을 적용하고 보관함의 클립 탭을 연다', (tester) async {
    await pump(tester);
    await tester.tap(card('반복 듣기'));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('study-start')));
    await tester.pumpAndSettle();
    expect(AppConfig.loopSegment, isTrue);
    expect(AppConfig.playWholeClip, isFalse);
    expect(AppConfig.libraryTab, CollectionShellScreen.clipTab);
    expect(CollectionShellScreen.requestedTab.value,
        CollectionShellScreen.clipTab);
    expect(find.text('보관함'), findsOneWidget);
  });

  testWidgets('쇼츠로 발견하기는 쇼츠로 가고 보관함 탭은 건드리지 않는다', (tester) async {
    await pump(tester);
    await tester.tap(find.text('쇼츠로 발견하기'));
    await tester.pumpAndSettle();
    expect(find.text('쇼츠'), findsOneWidget);
    expect(AppConfig.libraryTab, CollectionShellScreen.wordTab);
    expect(CollectionShellScreen.requestedTab.value, isNull);
  });

  testWidgets('클립으로 보기는 보관함의 클립 탭으로 간다', (tester) async {
    await pump(tester);
    await tester.tap(find.text('클립으로 보기'));
    await tester.pumpAndSettle();
    expect(find.text('보관함'), findsOneWidget);
    expect(AppConfig.libraryTab, CollectionShellScreen.clipTab);
  });

  for (final (label, size, scale, stacked) in [
    ('넓은 화면', const Size(440, 1400), 1.0, false),
    ('좁은 화면', const Size(300, 1600), 1.0, true),
    ('큰 글자', const Size(440, 2400), 1.5, true),
  ]) {
    testWidgets('$label이면 카드를 ${stacked ? '세로로 쌓는다' : '나란히 둔다'}',
        (tester) async {
      await pump(tester, size: size, textScale: scale);
      final a = tester.getTopLeft(card('따라 말하기'));
      final b = tester.getTopLeft(card('반복 듣기'));
      if (stacked) {
        expect(b.dy, greaterThan(a.dy));
        expect(b.dx, closeTo(a.dx, 0.5));
      } else {
        expect(b.dy, closeTo(a.dy, 0.5));
        expect(b.dx, greaterThan(a.dx));
      }
      expect(tester.takeException(), isNull);
    });
  }
}
