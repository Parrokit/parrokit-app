// 보관함 검색의 종류 칩(반복 703).
//
// 고른 칩만 켜져야 하고, 다른 종류에는 있는데 고른 종류에만 없으면
// '단어가 없어요'처럼 고른 종류를 말해야 한다. 기존 테스트는 어디에도
// 없는 경우와, 결과가 있을 때만 그 글을 보는 경우만 봤다.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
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
}
