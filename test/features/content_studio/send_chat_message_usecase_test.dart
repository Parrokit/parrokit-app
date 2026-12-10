// 챗봇 보내기가 빈칸만 든 글을 막는지(정리 잡 반복 895).
//
// 이 쓰임새를 직접 보는 테스트가 없어서 `text.trim()`을 빼도 통과했다. 지금은
// `ChatBotProvider.sendMessage`가 먼저 막지만, 이 줄이 서버 앞 마지막 문이다.
// 빠지면 이 쓰임새를 다른 길로 부를 때 빈칸만 든 글이 저장소(서버)까지 간다.
//
// 실행: flutter test test/features/content_studio/send_chat_message_usecase_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/features/content-studio/chat-bot/domain/entities/ai_chat_message.dart';
import 'package:parrokit/features/content-studio/chat-bot/domain/repositories/ai_chat_repository.dart';
import 'package:parrokit/features/content-studio/chat-bot/domain/usecases/send_chat_message_usecase.dart';

class _Repo implements AiChatRepository {
  final sent = <String>[];

  @override
  Future<AiChatMessage> sendMessage(String text, List<AiChatMessage> history,
      String model, String chatbotMode) async {
    sent.add(text);
    throw UnimplementedError('답은 이 테스트에서 보지 않는다');
  }

  @override
  Future<({int usedToday, int dailyLimit, int remainingToday})>
      fetchUsage() async => (usedToday: 0, dailyLimit: 0, remainingToday: 0);
}

void main() {
  test('빈칸만 든 글은 보내지 않고 막는다', () async {
    final repo = _Repo();
    await expectLater(
        SendChatMessageUseCase(repo).call(' \n ', const [], 'm', 'video'),
        throwsA(isA<Exception>()));
    expect(repo.sent, isEmpty);
  });

  test('글자가 있으면 그대로 보낸다', () async {
    final repo = _Repo();
    await expectLater(
        SendChatMessageUseCase(repo).call(' 안녕 ', const [], 'm', 'video'),
        throwsA(isA<UnimplementedError>()));
    expect(repo.sent, [' 안녕 ']);
  });
}
