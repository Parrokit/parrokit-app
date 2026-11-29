// 고치기 창이 오늘 남은 횟수를 안 보여 줬다(6차 반복 72).
//
// 단어 추가 창은 머리에 두 한도를 띄워 주고(AssistUsagePair), 문장 고치기
// 창도 띄워 준다. **단어 고치기 창만 안 띄웠다.** 다 쓰고 나서야 '다 썼어요'를
// 보니, 그 전에 몇 번 남았는지 알 길이 없었다.
//
// 줄을 새로 더하지 않고 있는 꼬리말에 잇는다 - 시트가 한 줄 길어지면 작은
// 화면에서 아래 단추가 접히는 자리로 밀려난다(반복 71에서 겪었다).
//
// 실행: flutter test test/features/collection/word_edit_usage_test.dart
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/content/my_word_store.dart';
import 'package:parrokit/core/content/sentence_assist.dart';
import 'package:parrokit/features/collection/shell/presentation/widgets/word_edit_sheet.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Assist implements SentenceAssist {
  _Assist({
    this.dailyLimit = 3,
    this.remainingToday = 2,
    this.exampleDailyLimit = 5,
    this.examplesRemainingToday = 4,
    this.assistCredits,
  });

  @override
  final int? dailyLimit;
  @override
  final int? remainingToday;
  @override
  final int? exampleDailyLimit;
  @override
  final int? examplesRemainingToday;
  @override
  final int? assistCredits;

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
    List<String> existingExamples = const [],
    int count = 1,
  }) async =>
      const WordSuggestion();
}

Future<MyWord> _addWord() async {
  await MyWordStore.add('guest', language: '영어', word: 'trend');
  return (await MyWordStore.loadFor('guest', '영어')).single;
}

Future<void> _open(WidgetTester tester, SentenceAssist assist) async {
  final word = await _addWord();
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(
      body: SingleChildScrollView(
        child: WordEditSheet(word: word, accountId: 'guest', assist: assist),
      ),
    ),
  ));
  await tester.pumpAndSettle();
}

String _text(WidgetTester tester, String key) =>
    tester.widget<Text>(find.byKey(ValueKey(key))).data!;

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('뜻·발음 꼬리말에 오늘 쓴 횟수를 적는다', (tester) async {
    // 한도 3, 남은 2 -> 오늘 1번 썼다.
    await _open(tester, _Assist(dailyLimit: 3, remainingToday: 2));
    expect(_text(tester, 'edit-word-autofill-hint'), contains('오늘 1/3회 사용'));
  });

  testWidgets('예문 꼬리말에도 적는다. 뜻·발음과 다른 한도다', (tester) async {
    await _open(
        tester,
        _Assist(
          dailyLimit: 3,
          remainingToday: 2,
          exampleDailyLimit: 5,
          examplesRemainingToday: 1,
        ));
    expect(_text(tester, 'edit-word-examples-hint'), contains('오늘 4/5회 사용'));
    // 두 한도를 섞으면 안 된다.
    expect(_text(tester, 'edit-word-examples-hint'), isNot(contains('/3회')));
  });

  // 서버가 주는 남은 횟수에는 패롯으로 사 둔 몫이 더해져 있다. 한도에서
  // 그냥 빼면 하루치를 다 쓴 사람도 '오늘 2/3회'로 보이고, 한 번 남은 줄
  // 알고 누르면 돈 주고 산 몫이 깎인다(5차 546).
  testWidgets('사 둔 몫은 하루치에서 빼지 않는다', (tester) async {
    await _open(
        tester,
        _Assist(
          dailyLimit: 3,
          remainingToday: 2, // 하루치 0 + 사 둔 2
          assistCredits: 2,
        ));
    expect(_text(tester, 'edit-word-autofill-hint'), contains('오늘 3/3회 사용'));
  });

  testWidgets('횟수를 모르면 꼬리말만 적는다', (tester) async {
    await _open(tester, _Assist(dailyLimit: null, remainingToday: null));
    expect(_text(tester, 'edit-word-autofill-hint'), isNot(contains('회 사용')));
  });

  // 식이 갈라지면 두 창이 같은 수를 다르게 말한다(5차 546에서 겪은 것).
  test('추가 창과 같은 식으로 센다', () {
    String used(String source, String getter) {
      final at = source.indexOf('int? get $getter =>');
      expect(at, greaterThan(0), reason: '$getter가 없다');
      return source.substring(at, source.indexOf(');', at));
    }

    final sheet = File(
            'lib/features/collection/shell/presentation/widgets/word_edit_sheet.dart')
        .readAsStringSync()
        .replaceAll(RegExp(r'\s+'), ' ');
    final add = File(
            'lib/features/collection/shell/presentation/widgets/word_collection_preview.dart')
        .readAsStringSync()
        .replaceAll(RegExp(r'\s+'), ' ');

    expect(used(sheet, '_assistUsed'), used(add, '_assistUsed'));
    expect(used(sheet, '_examplesUsed'), used(add, '_examplesUsed'));
  });
}
