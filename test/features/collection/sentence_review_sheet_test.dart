// 문장 복습 창(사용자 요청 2026-12-02: "문장도 단어처럼 복습").
//
// 실행: flutter test test/features/collection/sentence_review_sheet_test.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/content/default_conversation_sentences.dart';
import 'package:parrokit/core/content/sentence_review_store.dart';
import 'package:parrokit/core/content/word_review_store.dart';
import 'package:parrokit/features/collection/shell/presentation/widgets/sentence_review_sheet.dart';
import 'package:parrokit/features/collection/shell/presentation/widgets/word_review_deck.dart';
import 'package:shared_preferences/shared_preferences.dart';

DefaultConversationSentence _s(String id, {String translation = ''}) =>
    DefaultConversationSentence(
        id: id,
        language: '영어',
        text: 'Sentence $id',
        translation: translation,
        pronunciation: '',
        topic: '일상');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    // 소리 버튼(SpeakControls)이 TTS를 멈추고 설정한다. 테스트에서는 받아만 둔다.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
            const MethodChannel('flutter_tts'), (_) async => 1);
  });

  Future<void> pump(
      WidgetTester tester, List<DefaultConversationSentence> sentences) async {
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: SingleChildScrollView(
                child: SentenceReviewSheet(
                    accountId: 'guest', sentences: sentences)))));
    await tester.pump();
  }

  Future<void> tapKey(WidgetTester tester, String key) async {
    await tester.tap(find.byKey(ValueKey(key)));
    await tester
        .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump();
  }

  testWidgets('뜻은 보기를 누른 뒤에만, 답은 뜻을 본 뒤에만', (tester) async {
    await pump(tester, [_s('a', translation: '뜻 a')]);
    expect(find.text('Sentence a'), findsOneWidget);
    expect(find.text('뜻 a'), findsNothing);
    expect(find.byKey(const ValueKey('sentence-review-known')), findsNothing);
    await tapKey(tester, 'reveal-sentence');
    expect(find.text('뜻 a'), findsOneWidget);
    // 고르기 전에 다음에 나올 날을 적는다(단어와 같은 규칙).
    expect(
        find.byKey(const ValueKey('sentence-review-next-알아요')), findsOneWidget);
    expect(find.text('내일'), findsOneWidget);
  });

  testWidgets('답하면 기록하고 다음 문장으로, 다 하면 마친 화면', (tester) async {
    await pump(tester, [_s('a'), _s('b')]);
    await tapKey(tester, 'reveal-sentence');
    await tapKey(tester, 'sentence-review-known');
    expect(find.text('Sentence b'), findsOneWidget);
    await tapKey(tester, 'reveal-sentence');
    await tapKey(tester, 'sentence-review-easy');
    expect(find.byKey(const ValueKey('sentence-review-done')), findsOneWidget);
    // 첫 바퀴를 마치면 '오늘 문장 복습을 마쳤어요'(정리 잡 반복 823 - 바퀴별
    // 글을 아무도 안 봐서 `round == 0`을 뒤집어도 통과했다).
    expect(find.text('오늘 문장 복습을 마쳤어요'), findsOneWidget);
    expect(find.text('알아요 2개 · 다시 0개'), findsOneWidget);

    final saved =
        await tester.runAsync(() => SentenceReviewStore.loadAll('guest'));
    expect(saved!.keys.toSet(), {'a', 'b'});
    expect(saved['b']!.intervalDays, WordReviewStore.easyFirstInterval);
  });

  testWidgets("'다시' 고른 문장만 한 번 더 돈다", (tester) async {
    await pump(tester, [_s('a'), _s('b')]);
    await tapKey(tester, 'reveal-sentence');
    await tapKey(tester, 'sentence-review-again');
    await tapKey(tester, 'reveal-sentence');
    await tapKey(tester, 'sentence-review-known');
    expect(find.text('알아요 1개 · 다시 1개'), findsOneWidget);
    await tapKey(tester, 'sentence-review-again-round');
    expect(find.text("'다시' 고른 문장"), findsOneWidget);
    expect(find.text('Sentence a'), findsOneWidget);
    expect(find.text('1 / 1'), findsOneWidget);
    // '다시' 바퀴를 마치면 그 바퀴의 글로 맺는다.
    await tapKey(tester, 'reveal-sentence');
    await tapKey(tester, 'sentence-review-known');
    expect(find.text('다시 본 문장까지 끝냈어요'), findsOneWidget);
    expect(find.text('오늘 문장 복습을 마쳤어요'), findsNothing);
  });

  testWidgets('덱은 문장 이름으로 읽히고 0개면 없다', (tester) async {
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: Column(children: [
      WordReviewDeck(
          count: 3,
          noun: '문장',
          deckKey: const ValueKey('sentence-review-deck'),
          onTap: () {}),
      WordReviewDeck(count: 0, noun: '문장', onTap: () {}),
    ]))));
    expect(
        find.byWidgetPredicate(
            (w) => w is Semantics && w.properties.label == '오늘 다시 볼 문장 3개'),
        findsOneWidget);
    expect(find.byKey(const ValueKey('sentence-review-deck')), findsOneWidget);
    expect(find.byKey(const ValueKey('word-review-deck')), findsNothing);
    // 카드에 보이는 글도 '문장'이다. 전에는 화면 읽기 이름만 바뀌고 카드에는
    // '단어'가 그대로 적혀 있었다(2026-12-03).
    expect(find.text('문장'), findsOneWidget);
    expect(find.text('단어'), findsNothing);
  });
}
