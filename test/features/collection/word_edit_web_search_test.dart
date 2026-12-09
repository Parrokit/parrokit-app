// 단어 고치기에서도 웹 사전으로 찾아본다(2026-12-03, 사용자 요청).
//
// 단어 추가 시트에만 있던 '웹에서 찾기' 줄을 `WordWebSearchRow`로 빼서 두
// 시트가 함께 쓴다. 찾을 낱말과 언어는 시트에 지금 적힌 것을 따른다.
//
// 웹 화면(WebDocumentScreen)은 웹뷰라 테스트에서 그리지 않는다. 올라가는
// 길만 잡아 그 화면에 무엇을 넘겼는지 본다.
//
// 실행: flutter test test/features/collection/word_edit_web_search_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:parrokit/core/app/config/app_config.dart';
import 'package:parrokit/core/content/my_word_store.dart';
import 'package:parrokit/core/content/sentence_assist.dart';
import 'package:parrokit/core/content/word_search_url.dart';
import 'package:parrokit/features/collection/shell/presentation/widgets/word_collection_preview.dart';
import 'package:parrokit/features/collection/shell/presentation/widgets/word_edit_sheet.dart';
import 'package:parrokit/features/collection/shell/presentation/widgets/word_web_search_row.dart';
import 'package:parrokit/features/settings/more/presentation/web_document_screen.dart';

class _Assist implements SentenceAssist {
  @override
  int? get dailyLimit => 3;
  @override
  int? get remainingToday => 2;
  @override
  int? get exampleDailyLimit => 5;
  @override
  int? get examplesRemainingToday => 4;
  @override
  int? get assistCredits => null;
  @override
  int? get exampleCredits => null;
  @override
  int? get maxExamplesPerWord => 3;
  @override
  Future<void> refreshUsage() async {}
  @override
  dynamic noSuchMethod(Invocation i) =>
      throw UnsupportedError('${i.memberName}');
}

/// 올라간 화면을 그리지 않고 잡아 둔다.
class _Pushes extends NavigatorObserver {
  final routes = <Route<dynamic>>[];

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (route is MaterialPageRoute) routes.add(route);
  }
}

void main() {
  late _Pushes pushes;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    pushes = _Pushes();
    AppConfig.wordSearchSite = WordSearchSite.naver;
  });

  /// 올라간 웹 화면. 그리지 않고 만들기만 한다.
  WebDocumentScreen pushedScreen(WidgetTester tester) {
    expect(pushes.routes, hasLength(1));
    final route = pushes.routes.single as MaterialPageRoute;
    final screen = route.builder(tester.element(find.byType(Scaffold).first));
    // 그리기 전에 내린다(웹뷰는 테스트에서 못 그린다).
    route.navigator!.removeRoute(route);
    return screen as WebDocumentScreen;
  }

  Future<void> openEdit(WidgetTester tester, {String language = '영어'}) async {
    tester.view.physicalSize = const Size(440, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await MyWordStore.add('guest', language: language, word: 'trend');
    final word = (await MyWordStore.loadFor('guest', language)).single;
    await tester.pumpWidget(MaterialApp(
      navigatorObservers: [pushes],
      home: Scaffold(
        body: SingleChildScrollView(
          child:
              WordEditSheet(word: word, accountId: 'guest', assist: _Assist()),
        ),
      ),
    ));
    await tester.pumpAndSettle();
    pushes.routes.clear();
  }

  group('단어 고치기 시트', () {
    testWidgets('낱말 칸 위에 웹에서 찾기와 사이트 칩이 있다', (tester) async {
      await openEdit(tester);

      final row = find.byKey(const ValueKey('edit-word-web-search'));
      expect(row, findsOneWidget);
      expect(find.descendant(of: row, matching: find.text('웹에서 찾기')),
          findsOneWidget);
      expect(
          find.byKey(const ValueKey('word-search-site-label')), findsOneWidget);
      expect(
          tester.getTopLeft(row).dy,
          lessThan(tester
              .getTopLeft(find.byKey(const ValueKey('edit-word-word-input')))
              .dy));
    });

    testWidgets('누르면 지금 적힌 낱말을 고른 사이트에서 찾는 화면을 연다', (tester) async {
      await openEdit(tester);
      await tester.enterText(
          find.byKey(const ValueKey('edit-word-word-input')), ' momentum ');
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('search-word-web')));

      final screen = pushedScreen(tester);
      expect(screen.title, wordSearchTitle('momentum'));
      expect(
          screen.url,
          wordSearchUrl(
              language: '영어', word: 'momentum', site: WordSearchSite.naver));
    });

    testWidgets('시트에서 고른 언어의 사전을 연다', (tester) async {
      await openEdit(tester, language: '일본어');
      await tester.tap(find.byKey(const ValueKey('search-word-web')));

      expect(
          pushedScreen(tester).url,
          wordSearchUrl(
              language: '일본어', word: 'trend', site: WordSearchSite.naver));
    });

    testWidgets('낱말을 비우고 누르면 열지 않는다', (tester) async {
      await openEdit(tester);
      await tester.enterText(
          find.byKey(const ValueKey('edit-word-word-input')), '  ');
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('search-word-web')));
      await tester.pump();

      expect(pushes.routes, isEmpty);
      // 저장 단추 아래에 까닭이 적혀 있다(빈 낱말은 저장도 막는다).
      expect(find.byKey(const ValueKey('edit-word-notice')), findsOneWidget);
    });
  });

  group('공용 줄', () {
    Future<({List<String> calls})> openRow(WidgetTester tester,
        {required String word}) async {
      final calls = <String>[];
      await tester.pumpWidget(MaterialApp(
        navigatorObservers: [pushes],
        home: Scaffold(
          body: WordWebSearchRow(
            language: '영어',
            word: () => word,
            onNeedsWord: () => calls.add('needs-word'),
            onOpen: () => calls.add('open'),
          ),
        ),
      ));
      // 첫 화면이 올라간 것은 세지 않는다.
      pushes.routes.clear();
      return (calls: calls);
    }

    // 낱말이 없으면 단추를 흐리게 둔다(2026-12-09, 사용자 요청). 전에는
    // 눌러 보게 한 뒤 까닭을 알렸다.
    testWidgets('낱말이 없으면 단추가 꺼져 열지 않는다', (tester) async {
      final r = await openRow(tester, word: ' ');
      expect(
          tester
              .widget<ButtonStyleButton>(
                  find.byKey(const ValueKey('search-word-web')))
              .onPressed,
          isNull);
      await tester.tap(find.byKey(const ValueKey('search-word-web')));
      await tester.pump();

      expect(r.calls, isEmpty);
      expect(pushes.routes, isEmpty);
    });

    testWidgets('낱말이 있으면 열기 전에 알리고 연다', (tester) async {
      final r = await openRow(tester, word: 'bold');
      await tester.tap(find.byKey(const ValueKey('search-word-web')));

      expect(r.calls, ['open']);
      expect(pushedScreen(tester).title, wordSearchTitle('bold'));
    });

    testWidgets('사이트를 고르면 그 사이트로 찾고 칩 글자도 바뀐다', (tester) async {
      await openRow(tester, word: 'bold');
      await tester.tap(find.byKey(const ValueKey('word-search-site')));
      await tester.pumpAndSettle();
      // 목록에서는 지금 고른 사이트에만 체크가 붙는다(정리 잡 반복 825 - 체크를
      // 아무도 안 봐서 `site == AppConfig.wordSearchSite`를 뒤집어도 통과했다).
      Finder checkIn(WordSearchSite site) => find.descendant(
          of: find.byKey(ValueKey('word-search-site-${site.name}')),
          matching: find.byIcon(Icons.check_rounded));
      for (final site in WordSearchSite.values) {
        expect(checkIn(site),
            site == AppConfig.wordSearchSite ? findsOneWidget : findsNothing,
            reason: site.name);
      }
      await tester.tap(find.byKey(const ValueKey('word-search-site-google')));
      await tester.pumpAndSettle();

      expect(AppConfig.wordSearchSite, WordSearchSite.google);
      expect(
          tester
              .widget<Text>(
                  find.byKey(const ValueKey('word-search-site-label')))
              .data,
          WordSearchSite.google.label);

      await tester.tap(find.byKey(const ValueKey('search-word-web')));
      expect(
          pushedScreen(tester).url,
          wordSearchUrl(
              language: '영어', word: 'bold', site: WordSearchSite.google));
    });
  });

  test('추가 시트도 같은 줄을 쓰고 빈 낱말 안내 글은 그대로다', () {
    expect(wordSearchNeedsWordHint, '먼저 찾을 단어를 적어 주세요.');
  });
}
