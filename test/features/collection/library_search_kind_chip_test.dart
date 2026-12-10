// 보관함 검색의 종류 칩(반복 703).
//
// 고른 칩만 켜져야 하고, 다른 종류에는 있는데 고른 종류에만 없으면
// '단어가 없어요'처럼 고른 종류를 말해야 한다. 기존 테스트는 어디에도
// 없는 경우와, 결과가 있을 때만 그 글을 보는 경우만 봤다.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:parrokit/core/content/clip_sentence_match.dart';
import 'package:parrokit/core/content/my_word_store.dart';
import 'package:parrokit/features/collection/shell/presentation/library_search.dart';

final _data = LibrarySearchData(
  sentences: const [],
  words: [
    MyWord(id: 'w1', language: '영어', word: 'meet', meaning: '만나다'),
  ],
  clips: const [(1, '여행 영어')],
  segments: const [
    ClipSegmentRef(
      clipId: 1,
      clipTitle: '여행 영어',
      segmentId: 10,
      startMs: 0,
      endMs: 1000,
      original: 'Where is the station?',
      translation: '역이 어디예요?',
    ),
  ],
);

Future<void> openAndSearch(WidgetTester tester, String query) async {
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(
      body: SizedBox(
        height: 500,
        child: LibrarySearchSheet(
          accountId: 'guest',
          onOpenClip: (_) {},
          load: () async => _data,
        ),
      ),
    ),
  ));
  await tester.pumpAndSettle();
  await tester.enterText(
      find.byKey(const ValueKey('library-search-field')), query);
  await tester.pump();
}

bool chipSelected(WidgetTester tester, String name) => tester
    .widget<ChoiceChip>(find.byKey(ValueKey('library-search-kind-$name')))
    .selected;

void main() {
  testWidgets('처음엔 전체 칩만 켜지고, 누른 칩으로 옮겨 간다', (tester) async {
    await openAndSearch(tester, '역이');

    expect(chipSelected(tester, 'all'), isTrue);
    expect(chipSelected(tester, 'words'), isFalse);

    await tester.tap(find.byKey(const ValueKey('library-search-kind-words')));
    await tester.pump();

    expect(chipSelected(tester, 'all'), isFalse);
    expect(chipSelected(tester, 'words'), isTrue);
  });

  testWidgets('다른 종류에는 있고 고른 종류에만 없으면 고른 종류를 말한다', (tester) async {
    await openAndSearch(tester, '역이');
    await tester.tap(find.byKey(const ValueKey('library-search-kind-words')));
    await tester.pump();

    expect(
        tester
            .widget<Text>(find.byKey(const ValueKey('library-search-empty')))
            .data,
        "'역이'에 맞는 단어가 없어요.");
  });

  // 검색어 앞뒤 빈칸(정리 잡 반복 881). 위 테스트는 빈칸 없는 말만 쳐서, 빈 화면
  // 판단과 '없어요' 글의 `.trim()`을 빼도 통과했다 - 그러면 빈칸만 쳐도 "'   ' 검색
  // 결과가 없어요."가 뜨고, 없다는 글에 친 빈칸이 그대로 끼어든다.
  testWidgets('빈칸만 치면 처음 안내, 없다는 글에는 뗀 검색어를 쓴다', (tester) async {
    await openAndSearch(tester, '   ');
    expect(find.text(librarySearchScopeHint), findsOneWidget);
    expect(find.byKey(const ValueKey('library-search-empty')), findsNothing);

    await tester.enterText(
        find.byKey(const ValueKey('library-search-field')), '  zzz  ');
    await tester.pump();
    expect(
        tester
            .widget<Text>(find.byKey(const ValueKey('library-search-empty')))
            .data,
        "'zzz' 검색 결과가 없어요.");

    await tester.enterText(
        find.byKey(const ValueKey('library-search-field')), ' 역이 ');
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('library-search-kind-words')));
    await tester.pump();
    expect(
        tester
            .widget<Text>(find.byKey(const ValueKey('library-search-empty')))
            .data,
        "'역이'에 맞는 단어가 없어요.");
  });

  // 반복 749: 커버리지(반복 743)에서 안 돌던 두 길. 검색 칸의 지우기 단추와,
  // 단어를 열었다 닫으면 목록을 다시 읽는 것(그 사이 고쳤을 수 있다).
  group('지우기·다시 읽기', () {
    late int loads;

    Future<void> open(WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({});
      loads = 0;
      tester.view.physicalSize = const Size(440, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: SizedBox(
            height: 900,
            child: LibrarySearchSheet(
              accountId: 'guest',
              onOpenClip: (_) {},
              load: () async {
                loads++;
                return _data;
              },
            ),
          ),
        ),
      ));
      await tester.pumpAndSettle();
    }

    testWidgets('지우기를 누르면 칸이 비고 처음 안내로 돌아간다', (tester) async {
      await open(tester);
      await tester.enterText(
          find.byKey(const ValueKey('library-search-field')), '역이');
      await tester.pump();
      expect(find.text(librarySearchScopeHint), findsNothing);

      await tester.tap(find.byTooltip('지우기'));
      await tester.pump();
      expect(
          tester
              .widget<TextField>(
                  find.byKey(const ValueKey('library-search-field')))
              .controller!
              .text,
          isEmpty);
      expect(find.text(librarySearchScopeHint), findsOneWidget);
      expect(find.byTooltip('지우기'), findsNothing);
    });

    testWidgets('단어를 열었다 닫으면 목록을 다시 읽는다', (tester) async {
      await open(tester);
      expect(loads, 1);
      await tester.enterText(
          find.byKey(const ValueKey('library-search-field')), 'meet');
      await tester.pump();
      await tester.tap(find.text('meet').last);
      await tester.pumpAndSettle();

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(loads, 2);
    });
  });
}
