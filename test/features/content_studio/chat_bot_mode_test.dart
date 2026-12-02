// 챗봇 모드 글자는 chat_bot_text.dart의 상수 셋에서만 꺼낸다(정리 잡 반복 297).
//
// 서버(`chatbotFlow`)가 쓰는 값과 같아야 하는 이름인데, 챗봇 시트·모드 고르기
// 시트·색 고르개·provider가 'general'·'tts'·'video'를 열두 자리에 손으로 적고
// 있었다. 한 자리만 어긋나면 그 모드에서 안내 칸이 안 뜨거나 색이 일반으로
// 돌아간다 — 조용하다.
//
// 실행: flutter test test/features/content_studio/chat_bot_mode_test.dart
import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/features/content-studio/chat-bot/domain/entities/ai_chat_message.dart';
import 'package:parrokit/features/content-studio/chat-bot/domain/repositories/ai_chat_repository.dart';
import 'package:parrokit/features/content-studio/chat-bot/domain/usecases/send_chat_message_usecase.dart';
import 'package:parrokit/features/content-studio/chat-bot/presentation/chat_bot_provider.dart';
import 'package:parrokit/features/content-studio/chat-bot/presentation/chat_bot_text.dart';
import 'package:parrokit/features/content-studio/chat-bot/presentation/widgets/gradient_helper.dart';

class _Repo implements AiChatRepository {
  @override
  Future<AiChatMessage> sendMessage(
          String text, List<AiChatMessage> history, String m, String mode) =>
      Completer<AiChatMessage>().future;

  @override
  Future<({int usedToday, int dailyLimit, int remainingToday})>
      fetchUsage() async => (usedToday: 0, dailyLimit: 30, remainingToday: 30);
}

void main() {
  test('모드 값은 서버와 같은 글자다', () {
    expect([chatBotGeneralMode, chatBotTtsMode, chatBotVideoMode],
        ['general', 'tts', 'video']);
  });

  test('모드마다 색이 다르고 모르는 모드는 일반 색이다', () {
    final general = getGradientForMode(chatBotGeneralMode).colors;
    final tts = getGradientForMode(chatBotTtsMode).colors;
    final video = getGradientForMode(chatBotVideoMode).colors;
    expect(tts, isNot(general));
    expect(video, isNot(general));
    expect(video, isNot(tts));
    expect(getGradientForMode('없는 모드').colors, general);
  });

  test('provider는 일반 모드로 시작하고 새 대화면 일반으로 돌아온다', () {
    final p = ChatBotProvider(useCase: SendChatMessageUseCase(_Repo()));
    expect(p.chatbotMode, chatBotGeneralMode);
    p.updateChatbotMode(chatBotVideoMode);
    expect(p.chatbotMode, chatBotVideoMode);
    p.resetChatbot();
    expect(p.chatbotMode, chatBotGeneralMode);
  });

  test('챗봇 폴더 다섯 파일은 모드 글자를 손으로 적지 않는다', () {
    const dir = 'lib/features/content-studio/chat-bot/presentation';
    const files = [
      '$dir/chat_bot_provider.dart',
      '$dir/widgets/chat_bot_sheet.dart',
      '$dir/widgets/routing_bottom_sheet.dart',
      '$dir/widgets/gradient_helper.dart',
      // 반복 298에서 더했다.
      '$dir/widgets/chat_bubble.dart',
    ];
    final literal = RegExp(r"'(general|tts|video)'");
    for (final path in files) {
      final hits = File(path)
          .readAsLinesSync()
          .map((l) => l.split('//').first)
          .where(literal.hasMatch)
          .toList();
      expect(hits, isEmpty, reason: path);
    }
  });

  // 영상 화면은 챗봇을 영상 모드로 열고, 추천을 받으면 영상 탭으로 온 것만
  // 받는다(정리 잡 반복 298). 보내는 쪽(말풍선·추천 시트)은 탭 번호를
  // ContentStudioHubScreen.videoTab으로 적는데 받는 쪽만 `2`였다. 탭 순서를
  // 바꾸면 받는 쪽만 남아 추천이 조용히 버려진다.
  test('영상 화면은 모드와 탭 번호를 이름으로 적는다', () {
    final code = File(
            'lib/features/content-studio/video/presentation/video_screen.dart')
        .readAsLinesSync()
        .map((l) => l.split('//').first)
        .join('\n');
    expect(code, contains('updateChatbotMode(chatBotVideoMode)'));
    expect(code, isNot(contains("updateChatbotMode('")));
    expect(code, contains('tabIndex != ContentStudioHubScreen.videoTab'));
    expect(RegExp(r'tabIndex\s*[!=]=\s*\d').hasMatch(code), isFalse);
    // 작업 확인 키('video')는 뜻이 달라 그대로 둔다.
    expect(code, contains("setWorkCheck(\n        'video',"));
  });
}
