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
