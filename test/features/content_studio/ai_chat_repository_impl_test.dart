// 챗봇 저장소: 서버 답을 말풍선으로, 사용량을 숫자로 옮기기(정리 잡 반복 260).
//
// `AiChatRepositoryImpl`(21줄)은 테스트에서 돌지 않았다(Provider 테스트는 저장소를 통째로
// 가짜로 바꿨다). 틀리면 남은 횟수가 엉뚱하게 보이거나 추천 단추 자료가 빠진다.
//
// - 답: 글·추천 프롬프트·행동 종류·행동 자료·남은 횟수·하루 한도를 옮기고, 사용자 말이 아니다
// - 숫자는 소수로 와도 정수로, 없으면 null(행동 자료도)
// - 서버 넘어짐은 그대로 다시 던진다(Provider가 사람 말로 바꾼다)
// - 사용량: 칸이 없으면 쓴 횟수 0, 한도·남은 횟수는 서버 기본 한도(30)
//
// 실행: flutter test test/features/content_studio/ai_chat_repository_impl_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/features/content-studio/chat-bot/data/data_sources/ai_chat_remote_data_source.dart';
import 'package:parrokit/features/content-studio/chat-bot/data/repositories/ai_chat_repository_impl.dart';
import 'package:parrokit/features/content-studio/chat-bot/domain/entities/ai_chat_message.dart';

class _Remote extends AiChatRemoteDataSource {
  Map<String, dynamic> answer = {};
  Map<String, dynamic> usage = {};
  Object? failWith;
  final sent = <(String, int, String, String)>[];

  @override
  Future<Map<String, dynamic>> sendMessage(String text,
      List<AiChatMessage> history, String model, String chatbotMode) async {
    sent.add((text, history.length, model, chatbotMode));
    if (failWith != null) throw failWith!;
    return answer;
  }

  @override
  Future<Map<String, dynamic>> fetchUsage() async {
    if (failWith != null) throw failWith!;
    return usage;
  }
}

void main() {
  late _Remote remote;
  late AiChatRepositoryImpl repo;

  setUp(() {
    remote = _Remote();
    repo = AiChatRepositoryImpl(remote);
  });

  group('답', () {
    test('칸을 옮기고 사용자 말이 아니다', () async {
      remote.answer = {
        'text': '안녕하세요',
        'recommendedPrompt': '바다 영상',
        'actionType': chatActionScriptRecommendation,
        'actionData': {
          'scripts': ['a']
        },
        'remainingToday': 12.0,
        'dailyLimit': 30,
      };
      const history = [AiChatMessage(text: '앞 말', isUser: true)];
      final m = await repo.sendMessage('질문', history, 'gemini-x', 'tts');

      expect(remote.sent.single, ('질문', 1, 'gemini-x', 'tts'));
      expect(m.text, '안녕하세요');
      expect(m.isUser, isFalse);
      expect(m.recommendedPrompt, '바다 영상');
      expect(m.actionType, chatActionScriptRecommendation);
      expect(m.actionData, {
        'scripts': ['a']
      });
      expect(m.remainingToday, 12);
      expect(m.dailyLimit, 30);
    });

    test('없는 칸은 null', () async {
      remote.answer = {'text': '답'};
      final m = await repo.sendMessage('q', const [], 'm', 'general');
      expect(m.recommendedPrompt, isNull);
      expect(m.actionType, isNull);
      expect(m.actionData, isNull);
      expect(m.remainingToday, isNull);
      expect(m.dailyLimit, isNull);
    });

    test('행동 자료는 글 열쇠 맵으로 옮긴다', () async {
      remote.answer = {
        'text': '답',
        'actionData': <Object?, Object?>{'targetMode': 'video'},
      };
      final m = await repo.sendMessage('q', const [], 'm', 'general');
      expect(m.actionData, isA<Map<String, dynamic>>());
      expect(m.actionData!['targetMode'], 'video');
    });

    test('서버 넘어짐은 그대로 다시 던진다', () async {
      final boom = StateError('서버가 넘어졌다');
      remote.failWith = boom;
      await expectLater(
          repo.sendMessage('q', const [], 'm', 'general'), throwsA(same(boom)));
    });

    test('글이 없는 답은 받아들이지 않는다', () async {
      remote.answer = {'actionType': chatActionNone};
      await expectLater(repo.sendMessage('q', const [], 'm', 'general'),
          throwsA(isA<TypeError>()));
    });
  });

  group('사용량', () {
    test('숫자를 정수로 읽는다', () async {
      remote.usage = {
        'usedToday': 4.0,
        'dailyLimit': 50,
        'remainingToday': 46.0,
      };
      final u = await repo.fetchUsage();
      expect(u, (usedToday: 4, dailyLimit: 50, remainingToday: 46));
    });

    test('칸이 없으면 쓴 횟수 0, 한도·남은 횟수는 기본 한도', () async {
      final u = await repo.fetchUsage();
      expect(u.usedToday, 0);
      expect(u.dailyLimit, chatbotDailyLimitFallback);
      expect(u.remainingToday, chatbotDailyLimitFallback);
      expect(chatbotDailyLimitFallback, 30);
    });
  });
}
