// 만들기 도우미(챗봇) 시트에서 말 보내기(정리 잡 반복 470).
//
// 시트를 여는 것·모델 고르기는 묶여 있었지만(`chat_bot_model_sheet_test`),
// **적어서 보내는 길**(`_handleSend`·글이 있는지 보기)과 열 때 실어 온 첫
// 말을 보내는 길이 한 줄도 안 돌았다. 깨지면 빈칸이 보내지거나, 보낸 뒤에도
// 글이 칸에 남아 두 번 보내거나, 다른 화면에서 실어 온 첫 말이 안 간다.
//
// 실행: flutter test test/features/content_studio/chat_bot_sheet_send_test.dart
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:parrokit/core/shared/theme/app_theme.dart';
import 'package:parrokit/features/content-studio/chat-bot/domain/entities/ai_chat_message.dart';
import 'package:parrokit/features/content-studio/chat-bot/domain/repositories/ai_chat_repository.dart';
import 'package:parrokit/features/content-studio/chat-bot/domain/usecases/send_chat_message_usecase.dart';
import 'package:parrokit/features/content-studio/chat-bot/presentation/chat_bot_provider.dart';
import 'package:parrokit/features/content-studio/chat-bot/presentation/widgets/chat_bot_sheet.dart';

/// 보낸 말만 적고 답은 끝내 주지 않는 서버.
class _Repo implements AiChatRepository {
  final sent = <String>[];

  @override
  Future<AiChatMessage> sendMessage(
      String text, List<AiChatMessage> history, String m, String mode) {
    sent.add(text);
    return Completer<AiChatMessage>().future;
  }

  @override
  Future<({int usedToday, int dailyLimit, int remainingToday})>
      fetchUsage() async => (usedToday: 0, dailyLimit: 30, remainingToday: 30);
}

void main() {
  late _Repo repo;

  setUp(() => repo = _Repo());

  Future<void> open(WidgetTester tester, {String? initialMessage}) async {
    final provider = ChatBotProvider(useCase: SendChatMessageUseCase(repo));
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light,
      home: ChangeNotifierProvider.value(
        value: provider,
        child: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () =>
                    showChatBotSheet(context, initialMessage: initialMessage),
                child: const Text('열기'),
              ),
            ),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('열기'));
    // 첫 말을 보내면 '답 만드는 중' 줄이 끝없이 움직여 pumpAndSettle이 안
    // 끝난다. 시트가 다 올라올 만큼만 흘린다.
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  Finder field() => find.byType(TextField);
  String typed(WidgetTester tester) =>
      tester.widget<TextField>(field()).controller!.text;

  testWidgets('적고 보내기를 누르면 그 말을 보내고 칸을 비운다', (tester) async {
    await open(tester);
    await tester.enterText(field(), '자기소개 대본 만들어 줘');
    await tester.pump();
    await tester.tap(find.byIcon(Icons.send_rounded));
    await tester.pump();

    expect(repo.sent, ['자기소개 대본 만들어 줘']);
    expect(typed(tester), isEmpty, reason: '두 번 보내지 않게 비운다');
  });

  testWidgets('자판의 보내기(제출)로도 같은 길로 보낸다', (tester) async {
    await open(tester);
    await tester.enterText(field(), '영어 인사말');
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await tester.pump();

    expect(repo.sent, ['영어 인사말']);
    expect(typed(tester), isEmpty);
  });

  testWidgets('빈칸·공백뿐이면 보내지 않고 칸도 그대로 둔다', (tester) async {
    await open(tester);
    await tester.tap(find.byIcon(Icons.send_rounded));
    await tester.enterText(field(), '   ');
    await tester.tap(find.byIcon(Icons.send_rounded));
    await tester.pump();

    expect(repo.sent, isEmpty);
    expect(typed(tester), '   ');
  });

  testWidgets('열 때 실어 온 첫 말은 앞뒤 공백을 떼고 한 번 보낸다', (tester) async {
    await open(tester, initialMessage: '  이 영상 자막 만들어 줘 ');
    expect(repo.sent, ['이 영상 자막 만들어 줘']);
  });

  testWidgets('실어 온 첫 말이 공백뿐이면 보내지 않는다', (tester) async {
    await open(tester, initialMessage: '  ');
    expect(repo.sent, isEmpty);
  });
}
