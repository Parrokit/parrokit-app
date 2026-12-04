// 도우미 말풍선의 한 줄 코드(정리 잡 반복 543).
//
// 여러 줄 코드 덩이(복사 단추)는 `chatbot_notice_test`가 본다. 남은 것은 글
// 사이의 한 줄 코드(`이렇게`): 덩이처럼 크게 그리지 않고 글줄 안에 고정폭
// 글꼴로 칠해 둔다(밝은 테마는 진한 보라, 어두운 테마는 옅은 보라). 복사
// 단추는 없다 - 한 낱말마다 복사 단추가 붙으면 말이 읽히지 않는다.
//
// 실행: flutter test test/features/content_studio/chat_bubble_inline_code_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/shared/theme/app_theme.dart';
import 'package:parrokit/features/content-studio/chat-bot/domain/entities/ai_chat_message.dart';
import 'package:parrokit/features/content-studio/chat-bot/presentation/widgets/chat_bubble.dart';
import 'package:parrokit/features/content-studio/shared/studio_colors.dart';

void main() {
  Future<void> pump(WidgetTester tester, String text, ThemeData theme) async {
    await tester.pumpWidget(MaterialApp(
      theme: theme,
      home: Scaffold(
        body: ChatBubble(message: AiChatMessage(text: text, isUser: false)),
      ),
    ));
    await tester.pump();
  }

  Text code(WidgetTester tester, String word) =>
      tester.widget<Text>(find.text(word));

  testWidgets('한 줄 코드는 글줄 안에 고정폭으로, 복사 단추 없이', (tester) async {
    await pump(tester, '이 문장은 `Hello` 로 시작해요.', AppTheme.light);
    final style = code(tester, 'Hello').style!;
    expect(style.fontFamily, 'monospace');
    expect(style.color, StudioColors.generalPurple);
    expect(find.byIcon(Icons.copy_rounded), findsNothing);
  });

  testWidgets('어두운 테마에서는 옅은 보라', (tester) async {
    await pump(tester, '`Hello`', AppTheme.dark);
    expect(code(tester, 'Hello').style!.color, StudioColors.purpleLight);
  });

  testWidgets('여러 줄이면 덩이로 그리고 복사 단추가 있다', (tester) async {
    await pump(tester, '```\nline one\nline two\n```', AppTheme.light);
    expect(find.byIcon(Icons.copy_rounded), findsOneWidget);
  });
}
