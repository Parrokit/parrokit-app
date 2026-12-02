// 채팅 응답 actionType 값을 한 곳에서 꺼내고 서버와 맞춘다(정리 잡 반복 175).
//
// 값은 서버가 정한다(`ChatbotOutputSchema`의 `actionType` enum). 앱은 이 값으로
// 추천 문장을 꺼내고(`ai_chat_remote_data_source`), 모드를 바꾸고
// (`chat_bot_provider`), 말풍선 아래 단추를 고른다(`chat_bubble`). 세 파일
// 스물두 자리가 글자를 손으로 적었고 **서버와 맞추는 테스트가 없었다.**
// 한쪽 이름이 바뀌면 단추가 조용히 안 뜬다.
//
// 실행: flutter test test/features/content_studio/chat_action_type_test.dart
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/features/content-studio/chat-bot/domain/entities/ai_chat_message.dart';

const _chatDir = 'lib/features/content-studio/chat-bot';
const _declarationFile = '$_chatDir/domain/entities/ai_chat_message.dart';

/// 그 자리에 올 수 있는 값 글자(서버 enum의 꼴: 소문자와 밑줄).
final _literal = RegExp(
    r"'(none|ask_routing|change_mode|tts_trigger|video_trigger|script_recommendation|video_prompt_recommendation)'");

String _code(String path) => File(path)
    .readAsLinesSync()
    .where((line) => !line.trimLeft().startsWith('//'))
    .join('\n');

/// 서버 스키마의 actionType enum 값들.
List<String> _serverActionTypes() {
  final source = File('functions/src/contentStudioAi.ts').readAsStringSync();
  final at = source.indexOf('actionType: z.enum([');
  if (at < 0) throw StateError('서버 스키마에서 actionType enum을 못 찾았다');
  final block = source.substring(at, source.indexOf(']', at));
  return [for (final m in RegExp(r'"([a-z_]+)"').allMatches(block)) m.group(1)!];
}

List<String> _chatFiles() => [
      for (final entity in Directory(_chatDir).listSync(recursive: true))
        if (entity is File &&
            entity.path.endsWith('.dart') &&
            entity.path != _declarationFile)
          entity.path,
    ];

void main() {
  test('앱의 값이 서버 스키마와 같다', () {
    expect(chatActionTypes.toSet(), _serverActionTypes().toSet());
    expect(chatActionTypes.toSet().length, chatActionTypes.length);
  });

  test('채팅 코드는 값을 손으로 적지 않는다', () {
    final offenders = <String>[
      for (final path in _chatFiles())
        for (final m in _literal.allMatches(_code(path))) '$path: ${m.group(0)}',
    ];
    expect(offenders, isEmpty);
  });

  test('값을 쓰는 세 자리가 상수를 쓴다', () {
    // 틀린 이름(꼴 검사에 안 걸린다)으로 바뀌면 이 상수 참조가 사라진다.
    expect(_code('$_chatDir/data/data_sources/ai_chat_remote_data_source.dart'),
        contains('actionType == chatActionVideoPromptRecommendation'));
    expect(_code('$_chatDir/presentation/chat_bot_provider.dart'),
        contains('actionType == chatActionChangeMode'));
    expect(_code('$_chatDir/presentation/widgets/chat_bubble.dart'),
        contains('actionType == chatActionTtsTrigger'));
  });

  // 이 검사의 꼴이 살아 있는지(반복 154·155의 교훈).
  test('위 검사가 값을 실제로 찾는다', () {
    expect(_serverActionTypes(), contains('video_prompt_recommendation'));
    expect(_serverActionTypes().length, greaterThanOrEqualTo(7));
    expect(_literal.hasMatch("actionType == 'tts_trigger'"), isTrue);
    expect(_literal.hasMatch('chatActionTtsTrigger'), isFalse);
    expect(_chatFiles(),
        contains('$_chatDir/presentation/widgets/chat_bubble.dart'));
    expect(_chatFiles(), isNot(contains(_declarationFile)));
  });
}
