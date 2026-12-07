// 자막 만들기 진행 카드의 '번역 중' 단계 글(정리 잡 반복 665).
//
// 묶음 진행 수는 번역 중이고 전체 수를 알 때만 붙인다
// (`sttTotal > 0 && sttState == translating`). 테스트가 없어서 `||`로 바꿔도
// 통과했다 - 그러면 수를 모르는 번역 중엔 '(0/0)'이, 다른 단계에선 남은 수가 붙는다.
//
// 실행: flutter test test/features/content_studio/stt_progress_label_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/features/content-studio/captioning/presentation/models/edit_state.dart';
import 'package:parrokit/features/content-studio/captioning/presentation/widgets/stt_progress_card.dart';

void main() {
  Future<void> show(WidgetTester tester, SttProcessState state, int progress,
          int total) =>
      tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: SttProgressCard(
              sttState: state, sttProgress: progress, sttTotal: total),
        ),
      ));

  testWidgets('번역 중이고 전체 수를 알면 진행 수를 붙인다', (tester) async {
    await show(tester, SttProcessState.translating, 2, 5);
    expect(find.text('번역 중 (2/5)'), findsOneWidget);
  });

  testWidgets('번역 중이어도 전체 수를 모르면 수를 안 붙인다', (tester) async {
    await show(tester, SttProcessState.translating, 0, 0);
    expect(find.text('번역 중'), findsOneWidget);
    expect(find.textContaining('(0/0)'), findsNothing);
  });

  testWidgets('다른 단계에서는 남은 수가 있어도 붙이지 않는다', (tester) async {
    await show(tester, SttProcessState.transcribing, 1, 5);
    expect(find.text('번역 중'), findsOneWidget);
    expect(find.textContaining('(1/5)'), findsNothing);
  });
}
