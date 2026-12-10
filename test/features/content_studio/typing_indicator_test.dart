// 챗봇이 답을 만드는 동안의 줄(정리 잡 반복 440).
//
// 돌고 있는 표시와 '답변을 만들고 있다'는 말을 두고, 앞의 동그라미는 지금
// 대화 갈래(일반·음성·영상)의 색을 따른다. 테스트 파일이 없었다.
//
// 실행: flutter test test/features/content_studio/typing_indicator_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/shared/theme/app_theme.dart';
import 'package:parrokit/features/content-studio/chat-bot/presentation/chat_bot_provider.dart';
import 'package:parrokit/features/content-studio/chat-bot/presentation/chat_bot_text.dart';
import 'package:parrokit/features/content-studio/chat-bot/presentation/widgets/gradient_helper.dart';
import 'package:parrokit/features/content-studio/chat-bot/presentation/widgets/typing_indicator.dart';
import 'package:provider/provider.dart';

void main() {
  Future<ChatBotProvider> pump(WidgetTester tester) async {
    final provider = ChatBotProvider();
    addTearDown(provider.dispose);
    await tester.pumpWidget(ChangeNotifierProvider<ChatBotProvider>.value(
      value: provider,
      child: MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(body: TypingIndicator()),
      ),
    ));
    return provider;
  }

  LinearGradient avatar(WidgetTester tester) {
    final box = tester.widget<Container>(find
        .ancestor(
            of: find.byIcon(Icons.auto_awesome_rounded),
            matching: find.byType(Container))
        .first);
    return (box.decoration! as BoxDecoration).gradient! as LinearGradient;
  }

  testWidgets('돌고 있는 표시와 답을 만드는 중이라는 말', (tester) async {
    await pump(tester);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('AI가 답변을 생성하고 있어요'), findsOneWidget);
  });

  testWidgets('앞 동그라미는 지금 대화 갈래의 색을 따른다', (tester) async {
    final provider = await pump(tester);
    expect(
        avatar(tester).colors, getGradientForMode(provider.chatbotMode).colors);

    provider.updateChatbotMode(chatBotTtsMode);
    await tester.pump();
    expect(avatar(tester).colors, getGradientForMode(chatBotTtsMode).colors);
    expect(avatar(tester).colors,
        isNot(getGradientForMode(chatBotGeneralMode).colors));
  });
}
