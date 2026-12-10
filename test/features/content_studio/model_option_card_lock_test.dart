// 챗봇 모델 고르기 카드의 '잠김 까닭' 줄(반복 725).
//
// 잠겼고 까닭이 있을 때만 까닭을 적는다(`locked && lockedReason != null`).
// `==`로 바꿔도 통과했다. 그러면 유료 전용 모델에 까닭이 안 보이고, 까닭
// 없이 잠근 카드는 `lockedReason!`로 넘어진다.
//
// 실행: flutter test test/features/content_studio/model_option_card_lock_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/shared/theme/app_theme.dart';
import 'package:parrokit/features/content-studio/chat-bot/presentation/widgets/model_selector_sheet.dart';

void main() {
  Future<void> show(WidgetTester tester,
      {required bool locked, String? reason}) async {
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(
        body: ModelOptionCard(
          title: 'Pro',
          description: '깊게 생각해요',
          speedText: '느림',
          costText: '비쌈',
          isSelected: false,
          accentColor: Colors.blue,
          onTap: () {},
          locked: locked,
          lockedReason: reason,
        ),
      ),
    ));
  }

  final reason = find.byKey(const ValueKey('model-locked-reason'));

  testWidgets('잠겼고 까닭이 있으면 까닭을 적는다', (tester) async {
    await show(tester, locked: true, reason: '유료 플랜에서 쓸 수 있어요');
    expect(find.text('유료 플랜에서 쓸 수 있어요'), findsOneWidget);
  });

  testWidgets('까닭 없이 잠갔으면 까닭 줄 없이 그린다', (tester) async {
    await show(tester, locked: true);
    expect(reason, findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('잠기지 않았으면 까닭이 있어도 적지 않는다', (tester) async {
    await show(tester, locked: false, reason: '쓰지 않는 까닭');
    expect(reason, findsNothing);
  });
}
