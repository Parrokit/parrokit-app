// 단어 창 오른쪽 아래의 '오늘 다시 볼 단어' 덱(사용자 요청).
//
// 전에는 목록 맨 위의 한 줄뿐이라 **내려가면 사라졌다**. 덱은 따라다닌다.
// 홈에도 띄워 봤지만 문장 기록 숫자를 덮어서 **단어 창에만** 둔다
// (사용자 결정 2026-12-01).
//
// 기한 판단과 복습 창 여는 길은 `word_review_entry.dart` 한 곳이다 - 목록
// 맨 위 줄과 덱이 따로 판단하면 **같은 화면에서 숫자가 갈라진다**.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/content/my_word_store.dart';
import 'package:parrokit/core/content/word_review_store.dart';
import 'package:parrokit/features/collection/shell/presentation/widgets/word_review_entry.dart';
import 'package:parrokit/features/collection/shell/presentation/widgets/word_review_deck.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  String read(String path) => File(path)
      .readAsLinesSync()
      .where((line) => !line.trimLeft().startsWith('//'))
      .join('\n');

  MyWord word(String id, {String language = '영어'}) =>
      MyWord(id: id, language: language, word: id, meaning: '뜻');

  group('오늘 다시 볼 단어를 고른다', () {
    test('복습 기록이 없는 단어는 오늘 볼 단어다', () {
      final due = dueFrom(
          words: [word('apple'), word('banana')], reviews: const {});

      expect(due.count, 2);
      expect(due.isEmpty, isFalse);
    });

    test('기한이 안 된 단어는 고르지 않는다', () async {
      SharedPreferences.setMockInitialValues({});
      final now = DateTime(2026, 5, 1);
      await WordReviewStore.record('guest', 'apple',
          rating: ReviewRating.known, now: now);
      final reviews = await WordReviewStore.loadAll('guest');

      final today =
          dueFrom(words: [word('apple')], reviews: reviews, now: now);
      final later = dueFrom(
          words: [word('apple')],
          reviews: reviews,
          now: now.add(const Duration(days: 2)));

      expect(today.count, 0, reason: '방금 맞춘 단어가 바로 또 나오면 안 된다');
      expect(later.count, 1);
    });

    test('단어가 없으면 0', () {
      expect(dueFrom(words: const [], reviews: const {}).count, 0);
    });

    test('기한이 지난 것부터 앞에 온다', () {
      // 복습 창이 이 차례대로 보여 준다. 오래 밀린 것이 먼저다.
      final now = DateTime(2026, 5, 10);
      final due = dueFrom(words: [
        word('new'),
        word('old'),
      ], reviews: {
        'old': WordReview(dueAt: now.subtract(const Duration(days: 5))),
      }, now: now);

      expect(due.words.map((w) => w.id), ['old', 'new']);
    });
  });

  group('덱', () {
    Widget host(int count, {VoidCallback? onTap}) => MaterialApp(
          home: Scaffold(
            body: WordReviewDeck(count: count, onTap: onTap ?? () {}),
          ),
        );

    testWidgets('개수를 적는다', (tester) async {
      await tester.pumpWidget(host(12));
      expect(find.text('12'), findsOneWidget);
      expect(find.text('단어'), findsOneWidget);
    });

    testWidgets('0개면 아무것도 그리지 않는다', (tester) async {
      // 띄워 놓고 '0 단어'라고 적으면 누를 것이 없는데 누르게 된다.
      await tester.pumpWidget(host(0));
      expect(find.byKey(const ValueKey('home-word-review-deck')), findsNothing);
      expect(find.text('0'), findsNothing);
    });

    testWidgets('누르면 알린다', (tester) async {
      var tapped = 0;
      await tester.pumpWidget(host(3, onTap: () => tapped++));
      await tester.tap(find.byKey(const ValueKey('home-word-review-deck')));
      expect(tapped, 1);
    });

    // 두께가 개수를 말한다: 한 장 / 두 장 / 세 장까지만.
    //
    // 세 장에서 멈추는 것은 **그리는 꼴 자체가 막는다**(뒤 장을 두 개만
    // 그린다). 그래서 '몇 개부터 두꺼워지나'를 숫자로 바꿔 보는 변이는
    // 아무것도 바꾸지 않는다 — 억지로 잡는 테스트를 만들지 않고, 대신
    // **눈에 보이는 단계**를 못 박는다.
    testWidgets('개수가 늘면 두꺼워지고 세 장에서 멈춘다', (tester) async {
      for (final (count, cards) in [(1, 1), (2, 2), (6, 3), (99, 3)]) {
        await tester.pumpWidget(host(count));
        expect(find.byType(Container), findsNWidgets(cards),
            reason: '$count개');
      }
    });
  });

  group('여는 자리가 한 곳이다', () {
    const entry =
        'lib/features/collection/shell/presentation/widgets/word_review_entry.dart';

    test('복습 창을 만드는 자리가 그 한 곳뿐이다', () {
      final makers = Directory('lib')
          .listSync(recursive: true)
          .whereType<File>()
          .where((file) => file.path.endsWith('.dart'))
          .where((file) => read(file.path).contains('WordReviewSheet('))
          .map((file) => file.path)
          .toSet()
        // 창 자체를 선언한 파일은 뺀다.
        ..remove(
            'lib/features/collection/shell/presentation/widgets/word_collection_preview.dart');
      expect(makers, {entry},
          reason: 'openWordReview를 쓴다. 두 곳이 되면 넘기는 값이 갈라진다');
    });

    test('세는 자리도 그 한 곳뿐이다', () {
      final counters = Directory('lib')
          .listSync(recursive: true)
          .whereType<File>()
          .where((file) => file.path.endsWith('.dart'))
          .where((file) => read(file.path).contains('WordReviewStore.dueWords('))
          .map((file) => file.path)
          .toSet();
      expect(counters, {entry},
          reason: 'loadDueWords를 쓴다. 두 곳이 되면 홈과 보관함의 숫자가 갈라진다');
    });

    test('단어 창이 그 자리를 쓴다', () {
      final screen = read(
          'lib/features/collection/shell/presentation/widgets/word_collection_preview.dart');
      expect(screen, contains('openWordReview('));
      expect(screen, contains('dueFrom('));
    });

    test('덱과 맨 위 줄이 같은 수를 쓴다', () {
      // 둘이 따로 세면 **같은 화면에서** 숫자가 갈라진다. 처음엔 그냥
      // `count: due.length`가 있는지만 봤는데, 맨 위 줄이 그 글자를 들고
      // 있어서 **덱이 다른 수를 세게 바꿔도 지나갔다**. 자리마다 따로 본다.
      final screen = read(
          'lib/features/collection/shell/presentation/widgets/word_collection_preview.dart');

      String argsAfter(String marker) {
        final at = screen.indexOf(marker);
        expect(at, greaterThan(-1), reason: '$marker를 못 찾았다');
        return screen.substring(at, at + 120);
      }

      expect(argsAfter('WordReviewDeck('), contains('count: due.length'),
          reason: '덱이 다른 수를 세면 맨 위 줄과 갈라진다');
      expect(argsAfter('_ReviewSummary('), contains('count: due.length'),
          reason: '맨 위 줄이 다른 수를 세면 덱과 갈라진다');
    });

    test('홈에는 덱이 없다', () {
      // 홈에 띄워 봤더니 문장 기록 숫자를 덮었다(사용자 결정 2026-12-01).
      final home = read(
          'lib/features/home/dashboard/presentation/character_dashboard_screen.dart');
      expect(home.contains('WordReviewDeck'), isFalse);
    });
  });
}
