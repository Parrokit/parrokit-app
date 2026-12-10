// 문장 추가 창에서 저장을 누르면 적은 문장을 돌려주며 닫힌다(반복 718).
//
// `save()`의 `sentence != null`이면 돌려주며 닫기를 `==`로 바꿔도 통과했다.
// 그러면 다 적고 저장을 눌러도 창이 안 닫히고 문장도 안 들어간다. 기존
// 테스트는 채우기·한도·뒤로 가기만 봤다.
//
// 실행: flutter test test/features/home/add_sentence_save_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/content/add_sentence_controller.dart';
import 'package:parrokit/core/shared/widgets/app_bottom_sheet.dart';
import 'package:parrokit/features/home/dashboard/presentation/add_sentence_screen.dart';

void main() {
  testWidgets('다 적고 저장하면 그 문장을 돌려주며 닫힌다', (tester) async {
    Object? result;
    var closed = false;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              result = await showAppSheet<Object?>(
                context: context,
                builder: (_) => const AddSentenceScreen(language: '영어'),
              );
              closed = true;
            },
            child: const Text('열기'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('열기'));
    await tester.pumpAndSettle();

    await tester.enterText(
        find.byKey(const ValueKey('sentence-text')), ' Nice to meet you ');
    await tester.enterText(
        find.byKey(const ValueKey('sentence-translation')), '만나서 반가워요');
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('save-sentence')));
    await tester.pumpAndSettle();

    expect(closed, isTrue);
    expect(find.byKey(const ValueKey('sentence-text')), findsNothing);
    final added = result as AddedSentence;
    expect(added.language, '영어');
    expect(added.text, 'Nice to meet you');
    expect(added.translation, '만나서 반가워요');
  });
}
