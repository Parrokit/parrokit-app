// 챗봇의 '무엇을 할지 골라 주세요' 창(정리 잡 반복 387).
//
// 챗봇이 무엇을 도울지 못 정했을 때 띄운다. 카드를 누르면 챗봇의 일을 그
// 쪽으로 바꾸고 첫 마디를 대신 보낸다. **일을 바꾸기 전에 보내면** 챗봇이
// 앞의 일(그냥 대화)로 답한다. 화면 테스트가 없었다.
//
// 영상 카드는 `kVideoStudioEnabled`가 꺼져 있는 동안 숨는다(2026-11-14,
// 사용자 결정). 그래서 지금 돌릴 수 있는 것은 음성 카드와 닫기다.
//
// 실행: flutter test test/features/content_studio/chat_routing_sheet_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:parrokit/core/shared/theme/app_theme.dart';
import 'package:parrokit/features/content-studio/chat-bot/presentation/chat_bot_provider.dart';
import 'package:parrokit/features/content-studio/chat-bot/presentation/chat_bot_text.dart';
import 'package:parrokit/features/content-studio/chat-bot/presentation/widgets/routing_bottom_sheet.dart';
import 'package:parrokit/features/content-studio/video/domain/models/video_generation_models.dart';

class _Bot extends ChangeNotifier implements ChatBotProvider {
  /// 화면이 시킨 일(순서대로).
  final calls = <String>[];

  @override
  void updateChatbotMode(String mode) => calls.add('mode:$mode');

  @override
  Future<void> sendMessage(String text) async => calls.add('send:$text');

  @override
  dynamic noSuchMethod(Invocation i) =>
      throw UnsupportedError('${i.memberName}');
}

void main() {
  const title = '무엇을 할지 골라 주세요';

  Future<_Bot> open(WidgetTester tester) async {
    tester.view.physicalSize = const Size(440, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final bot = _Bot();
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => showRoutingBottomSheet(context, bot),
            child: const Text('열기'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('열기'));
    await tester.pumpAndSettle();
    return bot;
  }

  testWidgets('제목과 음성 만들기 카드가 보인다. 영상 카드는 영상 만들기를 켰을 때만 보인다', (tester) async {
    await open(tester);

    expect(find.text(title), findsOneWidget);
    expect(find.text('🎙️ 음성 만들기 요청'), findsOneWidget);
    expect(find.text('자연스러운 AI 목소리로 음성을 만들고 다듬어요.'), findsOneWidget);
    expect(find.text('🎬 영상 만들기'),
        kVideoStudioEnabled ? findsOneWidget : findsNothing);
  });

  testWidgets('음성 카드를 누르면 창을 닫고, 챗봇의 일을 음성으로 바꾼 뒤 첫 마디를 보낸다', (tester) async {
    final bot = await open(tester);
    await tester.tap(find.text('🎙️ 음성 만들기 요청'));
    await tester.pumpAndSettle();

    expect(bot.calls, ['mode:$chatBotTtsMode', 'send:음성 만들기를 하고 싶어']);
    expect(find.text(title), findsNothing);
  });

  testWidgets('카드의 설명을 눌러도 같은 일을 한다(카드 전체가 단추다)', (tester) async {
    final bot = await open(tester);
    await tester.tap(find.text('자연스러운 AI 목소리로 음성을 만들고 다듬어요.'));
    await tester.pumpAndSettle();

    expect(bot.calls, hasLength(2));
    expect(find.text(title), findsNothing);
  });

  testWidgets('닫기를 누르면 아무것도 보내지 않고 창만 닫힌다', (tester) async {
    final bot = await open(tester);
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();

    expect(bot.calls, isEmpty);
    expect(find.text(title), findsNothing);
    expect(find.text('열기'), findsOneWidget);
  });
}
