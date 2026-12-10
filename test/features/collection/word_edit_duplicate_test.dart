// 단어 고치기에서 이미 있는 단어로 바꾸면 '이미 저장한 단어예요.'라고 알린다
// (정리 잡 반복 826, `==`·`!=` 바꾸기). 저장소가 `duplicate`를 돌려주는 것은
// `word_rename_test`가 보지만, 시트가 그것을 저장 실패와 다른 말로 알리는지는
// 아무도 안 봐서 `result == WordEditResult.duplicate`를 뒤집어도 통과했다 -
// 그러면 이미 있는 단어로 바꿨을 때 '저장하지 못했어요'처럼 다시 해 보라는 말이 뜬다.
//
// 실행: flutter test test/features/collection/word_edit_duplicate_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/content/my_word_store.dart';
import 'package:parrokit/core/content/sentence_assist.dart';
import 'package:parrokit/features/collection/shell/presentation/widgets/word_edit_sheet.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
  Future<SentenceSuggestion> suggest(
          {required String language, required String text}) async =>
      const SentenceSuggestion();
  @override
  Future<SentenceComplete> complete({
    required String language,
    String text = '',
    String translation = '',
    String pronunciation = '',
    bool word = false,
  }) async =>
      const SentenceComplete();
  @override
  Future<WordSuggestion> suggestWord({
    required String language,
    required String word,
    String meaning = '',
    List<String> existingExamples = const [],
    int count = 1,
  }) async =>
      const WordSuggestion();
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('이미 있는 단어로 바꾸면 저장하지 않고 그렇다고 알린다', (tester) async {
    await MyWordStore.add('guest', language: '영어', word: 'apple');
    await MyWordStore.add('guest', language: '영어', word: 'trend');
    final trend = (await MyWordStore.loadFor('guest', '영어'))
        .singleWhere((w) => w.word == 'trend');
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child:
              WordEditSheet(word: trend, accountId: 'guest', assist: _Assist()),
        ),
      ),
    ));
    await tester.pumpAndSettle();

    await tester.enterText(
        find.byKey(const ValueKey('edit-word-word-input')), 'apple');
    await tester.ensureVisible(find.byKey(const ValueKey('edit-word-save')));
    await tester.tap(find.byKey(const ValueKey('edit-word-save')));
    await tester.pumpAndSettle();

    expect(find.text('이미 저장한 단어예요.'), findsOneWidget);
    final words =
        await tester.runAsync(() => MyWordStore.loadFor('guest', '영어'));
    expect(words!.map((w) => w.word).toSet(), {'apple', 'trend'});
  });

  // 저장할 때 앞뒤 빈칸(정리 잡 반복 882). 다른 테스트는 깨끗한 글만 넣어서
  // 저장 쪽 `.trim()`을 빼도 통과했다 - 그러면 빈칸만 든 예문 칸이 빈 예문으로
  // 저장되고, 화면에 돌려주는 단어·뜻·발음·예문에 빈칸이 붙는다.
  testWidgets('저장하면 앞뒤 빈칸을 떼고 빈칸뿐인 예문은 버린다', (tester) async {
    await MyWordStore.add('guest',
        language: '영어',
        word: 'trend',
        examples: const [
          WordExample(text: 'A new trend.', translation: '새 유행.'),
          WordExample(text: 'Trends change.', translation: '유행은 바뀐다.'),
        ]);
    final trend = (await MyWordStore.loadFor('guest', '영어')).single;
    MyWord? saved;
    await tester.pumpWidget(MaterialApp(
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () async {
            saved = await Navigator.of(context).push<MyWord>(MaterialPageRoute(
              builder: (_) => Scaffold(
                body: SingleChildScrollView(
                  child: WordEditSheet(
                      word: trend, accountId: 'guest', assist: _Assist()),
                ),
              ),
            ));
          },
          child: const Text('open'),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    Future<void> type(String key, String text) =>
        tester.enterText(find.byKey(ValueKey(key)), text);
    await type('edit-word-word-input', ' trend ');
    await type('edit-word-meaning-input', '  유행  ');
    await type('edit-word-pronunciation-input', ' 트렌드 ');
    await type('edit-word-example-0', '  A new trend.  ');
    await type('edit-word-example-meaning-0', ' 새 유행. ');
    await type('edit-word-example-1', '   ');
    await tester.ensureVisible(find.byKey(const ValueKey('edit-word-save')));
    await tester.tap(find.byKey(const ValueKey('edit-word-save')));
    await tester.pumpAndSettle();

    expect([saved!.word, saved!.meaning, saved!.pronunciation],
        ['trend', '유행', '트렌드']);
    expect([for (final e in saved!.examples) (e.text, e.translation)],
        [('A new trend.', '새 유행.')]);
  });

  // 유의어의 앞뒤 빈칸(정리 잡 반복 888). 유의어를 넣는 테스트가 깨끗한 글만 넣어서
  // `_addSynonym`의 `.trim()`을 빼도 통과했다 - 그러면 ' fad '가 빈칸째 저장되고,
  // ' FAD '는 'fad'와 다른 것으로 보아 겹쳐 들어간다.
  testWidgets('유의어는 앞뒤 빈칸을 떼고 넣고, 빈칸만 다른 것은 겹친다고 막는다', (tester) async {
    await MyWordStore.add('guest', language: '영어', word: 'trend');
    final trend = (await MyWordStore.loadFor('guest', '영어')).single;
    MyWord? saved;
    await tester.pumpWidget(MaterialApp(
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () async {
            saved = await Navigator.of(context).push<MyWord>(MaterialPageRoute(
              builder: (_) => Scaffold(
                body: SingleChildScrollView(
                  child: WordEditSheet(
                      word: trend, accountId: 'guest', assist: _Assist()),
                ),
              ),
            ));
          },
          child: const Text('open'),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    Future<void> addSynonym(String text) async {
      final input = find.byKey(const ValueKey('edit-word-synonym-input'));
      await tester.ensureVisible(input);
      await tester.enterText(input, text);
      await tester.tap(find.byKey(const ValueKey('edit-word-synonym-add')));
      await tester.pumpAndSettle();
    }

    await addSynonym('  fad  ');
    await addSynonym(' FAD ');
    expect(find.text('이미 있는 유의어예요.'), findsOneWidget);
    // 대문자가 든 것이 먼저 있어도 겹친다고 본다(정리 잡 반복 896). 위 두 줄은
    // 있던 쪽이 소문자라 있던 쪽의 `.toLowerCase()`를 빼도 통과했다.
    await addSynonym('Craze');
    await addSynonym('craze');
    expect(find.text('이미 있는 유의어예요.'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const ValueKey('edit-word-save')));
    await tester.tap(find.byKey(const ValueKey('edit-word-save')));
    await tester.pumpAndSettle();
    expect(saved!.synonyms, ['fad', 'Craze']);
  });

  // 예문 줄 번호는 1부터다(정리 잡 반복 838, `+ 1`↔`- 1` 바꾸기). 번호를 아무도
  // 안 봐서 `'${index + 1}'`을 `- 1`로 바꿔도 통과했다 - 그러면 첫 예문에 -1,
  // 둘째에 0이 붙는다.
  testWidgets('예문 줄은 1부터 번호를 단다', (tester) async {
    await MyWordStore.add('guest',
        language: '영어',
        word: 'trend',
        examples: const [
          WordExample(text: 'A new trend.', translation: '새 유행.'),
          WordExample(text: 'Trends change.', translation: '유행은 바뀐다.'),
        ]);
    final trend = (await MyWordStore.loadFor('guest', '영어')).single;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child:
              WordEditSheet(word: trend, accountId: 'guest', assist: _Assist()),
        ),
      ),
    ));
    await tester.pumpAndSettle();

    String numberOf(int index) => tester
        .widget<Text>(find
            .descendant(
                of: find
                    .ancestor(
                        of: find
                            .byKey(ValueKey('edit-word-example-remove-$index')),
                        matching: find.byType(Row))
                    .first,
                matching: find.byType(Text))
            .first)
        .data!;
    expect(numberOf(0), '1');
    expect(numberOf(1), '2');
  });
}
