// 챗봇 Provider: 답에 실린 할 일(모드 전환·안내·추천)과 실패 말(정리 잡 반복 248).
//
// 기존 `chat_bot_provider_test.dart`는 새 대화·사용량만 봤다. 답의 `actionType`에
// 따라 모드를 바꾸고 추천을 꺼내는 길은 테스트가 없었다. 깨지면 추천 단추가
// 조용히 안 뜬다.
//
// - 빈 말은 보내지 않는다
// - change_mode: 대상 모드로 바꾸고 답 말풍선에도 그 모드를 단다
// - ask_routing: 안내 대기 표시, 한 번 꺼내면 내려간다
// - script_recommendation: `scripts` 목록, 없으면 `text` 하나
// - video_prompt_recommendation: `recommendations`(빈 쌍은 버림), 없으면
//   `scripts`·`prompts`를 짝지음(프롬프트가 없으면 대본을 프롬프트로, 짧은 쪽까지)
// - 실패: 서버가 준 말이 있으면 그 말, 없거나 다른 오류면 정해 둔 말
//
// 실행: flutter test test/features/content_studio/chat_bot_provider_actions_test.dart
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/features/content-studio/chat-bot/domain/entities/ai_chat_message.dart';
import 'package:parrokit/features/content-studio/chat-bot/domain/repositories/ai_chat_repository.dart';
import 'package:parrokit/features/content-studio/chat-bot/domain/usecases/send_chat_message_usecase.dart';
import 'package:parrokit/features/content-studio/chat-bot/presentation/chat_bot_provider.dart';

class _Repo implements AiChatRepository {
  _Repo(this.answer);
  final Future<AiChatMessage> Function() answer;
  final sent = <(String, int, String, String)>[];

  @override
  Future<AiChatMessage> sendMessage(String text, List<AiChatMessage> history,
      String model, String chatbotMode) {
    sent.add((text, history.length, model, chatbotMode));
    return answer();
  }

  @override
  Future<({int usedToday, int dailyLimit, int remainingToday})>
      fetchUsage() async => (usedToday: 0, dailyLimit: 30, remainingToday: 30);
}

AiChatMessage _ai(String? action, [Map<String, dynamic>? data]) =>
    AiChatMessage(
        text: '답', isUser: false, actionType: action, actionData: data);

void main() {
  Future<(ChatBotProvider, _Repo)> send(AiChatMessage answer,
      {String text = '안녕'}) async {
    final repo = _Repo(() async => answer);
    final p = ChatBotProvider(useCase: SendChatMessageUseCase(repo));
    await p.sendMessage(text);
    return (p, repo);
  }

  test('빈 말은 보내지 않는다', () async {
    final (p, repo) = await send(_ai(null), text: '  ');
    expect(repo.sent, isEmpty);
    expect(p.messages, hasLength(1));
  });

  test('보낼 때 그 전 대화·고른 모델·모드를 싣는다', () async {
    final repo = _Repo(() async => _ai(null));
    final p = ChatBotProvider(useCase: SendChatMessageUseCase(repo));
    p.updateSelectedModel('gemini-x');
    p.updateChatbotMode('tts');
    await p.sendMessage('안녕');
    expect(repo.sent.single, ('안녕', 1, 'gemini-x', 'tts'));
    expect(p.messages.map((m) => m.isUser), [false, true, false]);
  });

  group('모드 전환', () {
    test('대상 모드로 바꾸고 답에도 그 모드를 단다', () async {
      final (p, _) =
          await send(_ai(chatActionChangeMode, {'targetMode': 'video'}));
      expect(p.chatbotMode, 'video');
      expect(p.messages.first.chatbotMode, 'video');
      // 사용자 말은 보낸 때의 모드 그대로.
      expect(p.messages[1].chatbotMode, 'general');
    });

    test('대상이 없으면 그대로', () async {
      final (p, _) = await send(_ai(chatActionChangeMode, {}));
      expect(p.chatbotMode, 'general');
    });

    // 모드는 change_mode일 때만 바꾼다. `actionType == change_mode &&
    // actionData != null`을 `||`로 바꿔도 통과했다(정리 잡 반복 669) - 그러면
    // 다른 할 일에 targetMode가 실려도 모드가 바뀌고, 데이터 없는 change_mode는
    // `actionData!`에서 넘어져 실패 말이 뜬다.
    test('다른 할 일에 대상 모드가 실려도 바꾸지 않는다', () async {
      final (p, _) =
          await send(_ai(chatActionTtsTrigger, {'targetMode': 'video'}));
      expect(p.chatbotMode, 'general');
    });

    test('데이터 없는 모드 전환은 그대로 두고 넘어지지 않는다', () async {
      final (p, _) = await send(_ai(chatActionChangeMode));
      expect(p.chatbotMode, 'general');
      expect(p.messages.first.text, '답');
    });
  });

  test('안내 대기는 한 번 꺼내면 내려간다', () async {
    final (p, _) = await send(_ai(chatActionAskRouting));
    expect(p.hasPendingRouting, isTrue);
    var notified = 0;
    p.addListener(() => notified++);
    p.consumePendingRouting();
    p.consumePendingRouting();
    expect(p.hasPendingRouting, isFalse);
    expect(notified, 1);
  });

  group('대본 추천', () {
    test('scripts 목록을 글로', () async {
      final (p, _) = await send(_ai(chatActionScriptRecommendation, {
        'scripts': ['a', 2]
      }));
      expect(p.pendingScriptRecommendations, ['a', '2']);
      p.consumeScriptRecommendation();
      expect(p.pendingScriptRecommendations, isNull);
    });

    test('scripts가 없으면 text 하나', () async {
      final (p, _) =
          await send(_ai(chatActionScriptRecommendation, {'text': '하나'}));
      expect(p.pendingScriptRecommendations, ['하나']);
    });

    test('둘 다 없거나 데이터가 없으면 없다', () async {
      expect(
          (await send(_ai(chatActionScriptRecommendation, {})))
              .$1
              .pendingScriptRecommendations,
          isNull);
      expect(
          (await send(_ai(chatActionScriptRecommendation)))
              .$1
              .pendingScriptRecommendations,
          isNull);
    });
  });

  group('영상 추천', () {
    test('recommendations 쌍을 다듬고 빈 쌍은 버린다', () async {
      final (p, _) = await send(_ai(chatActionVideoPromptRecommendation, {
        'recommendations': [
          {'script': ' 안녕 ', 'prompt': ' 바다 '},
          {'script': '', 'prompt': ' '},
          {'script': '대본만'},
          // 대본 칸이 없는 쌍(정리 잡 반복 863). 프롬프트만 빠진 쌍은 봤지만 대본만
          // 빠진 쌍은 없어서, `?? ''`을 `?? 'x'`로 바꿔도 통과했다 - 그러면
          // 대본 없는 추천에 'x'라는 대본이 붙어 그대로 영상 만들기로 넘어간다.
          {'prompt': '프롬프트만'},
          'not a map',
        ]
      }));
      expect(p.pendingVideoRecommendations, [
        {'script': '안녕', 'prompt': '바다'},
        {'script': '대본만', 'prompt': ''},
        {'script': '', 'prompt': '프롬프트만'},
      ]);
      p.consumeVideoRecommendations();
      expect(p.pendingVideoRecommendations, isNull);
    });

    test('쌍이 없으면 scripts·prompts를 짧은 쪽까지 짝짓는다', () async {
      final (p, _) = await send(_ai(chatActionVideoPromptRecommendation, {
        'scripts': ['a', 'b', 'c'],
        'prompts': ['p1', 'p2'],
      }));
      expect(p.pendingVideoRecommendations, [
        {'script': 'a', 'prompt': 'p1'},
        {'script': 'b', 'prompt': 'p2'},
      ]);
    });

    test('프롬프트가 없으면 대본을 프롬프트로', () async {
      final (p, _) = await send(_ai(chatActionVideoPromptRecommendation, {
        'scripts': ['a'],
        'prompts': [],
      }));
      expect(p.pendingVideoRecommendations, [
        {'script': 'a', 'prompt': 'a'},
      ]);
    });

    // 짝 중 한쪽만 비어도 버리지 않는다(`script.isNotEmpty || prompt.isNotEmpty`).
    // `&&`로 바꿔도 통과했다(정리 잡 반복 669).
    test('짝짓기에서 한쪽만 빈 쌍은 남기고 둘 다 빈 쌍만 버린다', () async {
      final (p, _) = await send(_ai(chatActionVideoPromptRecommendation, {
        'scripts': ['a', '', ''],
        'prompts': ['', 'p', ''],
      }));
      expect(p.pendingVideoRecommendations, [
        {'script': 'a', 'prompt': ''},
        {'script': '', 'prompt': 'p'},
      ]);
    });

    test('쓸 것이 없으면 빈 목록', () async {
      final (p, _) = await send(_ai(chatActionVideoPromptRecommendation, {
        'recommendations': [],
      }));
      expect(p.pendingVideoRecommendations, isEmpty);
    });
  });

  test('다른 할 일은 추천·안내를 남기지 않는다', () async {
    final (p, _) = await send(_ai(chatActionTtsTrigger, {
      'scripts': ['a']
    }));
    expect(p.hasPendingRouting, isFalse);
    expect(p.pendingScriptRecommendations, isNull);
    expect(p.pendingVideoRecommendations, isNull);
    expect(p.isTyping, isFalse);
  });

  group('실패', () {
    Future<ChatBotProvider> fail(Object error) async {
      final repo = _Repo(() async => throw error);
      final p = ChatBotProvider(useCase: SendChatMessageUseCase(repo));
      await p.sendMessage('안녕');
      return p;
    }

    test('서버가 준 말이 있으면 그 말', () async {
      final p = await fail(FirebaseFunctionsException(
          code: 'resource-exhausted', message: '오늘은 다 썼어요.'));
      expect(p.messages.first.text, '오늘은 다 썼어요.');
      expect(p.messages.first.isUser, isFalse);
      expect(p.isTyping, isFalse);
    });

    test('서버 말이 비었거나 다른 오류면 정해 둔 말', () async {
      expect(
          (await fail(
                  FirebaseFunctionsException(code: 'internal', message: ' ')))
              .messages
              .first
              .text,
          chatBotAnswerFailedMessage);
      expect((await fail(StateError('boom'))).messages.first.text,
          chatBotAnswerFailedMessage);
    });
  });

  test('모델·모드는 바뀔 때만 알린다', () {
    final p = ChatBotProvider(
        useCase: SendChatMessageUseCase(_Repo(() async => _ai(null))));
    var notified = 0;
    p.addListener(() => notified++);
    p.updateSelectedModel(p.selectedModel);
    p.updateChatbotMode(p.chatbotMode);
    expect(notified, 0);
    p.updateSelectedModel('m');
    p.updateChatbotMode('tts');
    expect(notified, 2);
  });
}
