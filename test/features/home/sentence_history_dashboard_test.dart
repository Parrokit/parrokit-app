import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/content/my_sentence_store.dart';
import 'package:parrokit/core/content/sentence_activity_store.dart';
import 'package:parrokit/core/content/sentence_review_store.dart';
import 'package:parrokit/core/content/word_review_store.dart';
import 'package:parrokit/features/home/dashboard/presentation/widgets/sentence_history_dashboard.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 기본으로 주던 예시 문장을 없앴으므로(5차) 테스트가 내 문장을 넣어 둔다.
const _texts = [
  'Hello there!',
  'How was your day?',
  'Can I get a coffee?',
  'Nice to meet you.',
  'Thank you so much.',
];

String idOf(String text) => MySentenceStore.idFor('영어', text);

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    MySentenceStore.cloud = null;
    for (final text in _texts) {
      await MySentenceStore.add('guest', language: '영어', text: text);
    }
  });

  testWidgets('듣기와 따라 말하기가 쌓이면 대시보드 숫자가 바로 오른다', (tester) async {
    await tester.pumpWidget(const MaterialApp(
        home: Scaffold(
            body: SingleChildScrollView(
                child: SentenceHistoryDashboard(
                    accountId: 'guest', language: '영어')))));
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump();
    expect(find.textContaining('아직 연습한 문장이 없어요'), findsOneWidget);

    await tester.runAsync(() async {
      await SentenceActivityStore.incrementListen(
          'guest', idOf('Hello there!'));
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pump();
    expect(find.text('1회'), findsOneWidget);
    expect(find.text('듣기'), findsOneWidget);
    expect(find.text('연습한 문장'), findsOneWidget);

    await tester.runAsync(() async {
      await SentenceActivityStore.incrementPractice(
          'guest', idOf('Hello there!'));
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pump();
    expect(find.text('Hello there!'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('새 디자인(compact)은 최근 문장을 3개까지만 보여주고 추천 문장은 뺀다',
      (tester) async {
    await tester.runAsync(() async {
      for (final text in _texts) {
        await SentenceActivityStore.incrementPractice('guest', idOf(text));
      }
    });
    Widget build(bool compact) => MaterialApp(
        home: Scaffold(
            body: SingleChildScrollView(
                child: SentenceHistoryDashboard(
                    accountId: 'guest', language: '영어', compact: compact))));

    int shown() => _texts.where((t) => find.text(t).evaluate().isNotEmpty).length;

    await tester.pumpWidget(build(false));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pump();
    expect(shown(), greaterThan(3));

    await tester.pumpWidget(build(true));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pump();
    expect(find.text('최근 연습한 문장'), findsOneWidget);
    expect(find.text('따라 말해보면 좋은 문장'), findsNothing);
    expect(shown(), 3);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  // '오늘 복습 N개'(사용자 요청 2026-12-03: "내 단어 기록에 오늘 복습 n개 버튼
  // 있는데, 내 문장 기록에도 만들어").
  group('오늘 복습 버튼', () {
    const reviewKey = ValueKey('sentence-history-review');

    Future<void> pump(WidgetTester tester) async {
      await tester.pumpWidget(const MaterialApp(
          home: Scaffold(
              body: SingleChildScrollView(
                  child: SentenceHistoryDashboard(
                      accountId: 'guest', language: '영어', compact: true)))));
      await tester
          .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump();
    }

    testWidgets('복습할 문장 수를 적고, 누르면 문장 복습 창이 열린다', (tester) async {
      await tester.runAsync(() =>
          SentenceActivityStore.incrementPractice('guest', idOf(_texts.first)));
      await pump(tester);
      expect(find.byKey(reviewKey), findsOneWidget);
      expect(find.text('오늘 복습 ${_texts.length}개'), findsOneWidget);

      await tester.tap(find.byKey(reviewKey));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('reveal-sentence')), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('따라 말한 적이 없어도 담아 둔 문장이 있으면 버튼이 있다', (tester) async {
      await pump(tester);
      expect(find.textContaining('아직 연습한 문장이 없어요'), findsOneWidget);
      expect(find.text('오늘 복습 ${_texts.length}개'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('복습을 적으면 수가 줄고, 다 하면 버튼이 사라진다', (tester) async {
      await pump(tester);
      await tester.runAsync(() async {
        await SentenceReviewStore.record('guest', idOf(_texts.first),
            rating: ReviewRating.known);
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      await tester.pump();
      expect(find.text('오늘 복습 ${_texts.length - 1}개'), findsOneWidget);

      await tester.runAsync(() async {
        for (final text in _texts.skip(1)) {
          await SentenceReviewStore.record('guest', idOf(text),
              rating: ReviewRating.known);
        }
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      await tester.pump();
      expect(find.byKey(reviewKey), findsNothing);
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('문장이 없으면 버튼이 없다', (tester) async {
      SharedPreferences.setMockInitialValues({});
      await pump(tester);
      expect(find.byKey(reviewKey), findsNothing);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  });

  test('최고 점수 꼬리말은 0%면 붙이지 않는다', () {
    expect(bestScoreLabel(null), '');
    expect(bestScoreLabel(0), '');
    expect(bestScoreLabel(0.004), '');
    expect(bestScoreLabel(0.86), ' · 최고 86%');
  });
}
