// 문장 탭의 언어·주제 줄(5차 333).
//
// 맨 앞 칸은 학습 언어 고르기, 그 뒤가 주제 칩이다. 고른 주제 하나만
// 켜져 있어야 한다.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/shared/widgets/learning_language_picker.dart';
import 'package:parrokit/features/collection/shell/presentation/widgets/sentence_filter_row.dart';

Future<List<String>> pumpRow(WidgetTester tester,
    {String category = '여행'}) async {
  final picked = <String>[];
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(
      body: SentenceFilterRow(
        language: 'ja',
        category: category,
        categories: const ['전체', '일상', '여행'],
        onLanguageChanged: (_) {},
        onCategoryChanged: picked.add,
      ),
    ),
  ));
  return picked;
}

bool selectedOf(WidgetTester tester, String label) =>
    tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, label)).selected;

void main() {
  testWidgets('맨 앞 칸은 학습 언어, 그 뒤로 주제 칩이 모두 놓인다', (tester) async {
    await pumpRow(tester);

    expect(find.byType(LearningLanguagePicker), findsOneWidget);
    expect(find.byType(ChoiceChip), findsNWidgets(3));
    expect(tester.takeException(), isNull);
  });

  testWidgets('고른 주제 칩 하나만 켜진다', (tester) async {
    await pumpRow(tester);

    expect(selectedOf(tester, '여행'), isTrue);
    expect(selectedOf(tester, '전체'), isFalse);
    expect(selectedOf(tester, '일상'), isFalse);
  });

  testWidgets('칩을 누르면 그 주제를 알린다', (tester) async {
    final picked = await pumpRow(tester);

    await tester.tap(find.text('일상'));
    expect(picked, ['일상']);
  });
}
