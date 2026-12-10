import 'package:parrokit/features/content-studio/tts/domain/repositories/tts_generation_repository.dart';
import 'package:parrokit/features/content-studio/tts/presentation/providers/tts_provider.dart';
import 'package:parrokit/features/content-studio/video/presentation/video_provider.dart';

/// 챗봇이 음성 탭으로 보낸 것을 음성 만들기 칸에 채운다(정리 잡 반복 395).
///
/// 전에는 허브 화면의 `build` 안, 챗봇 단추의 콜백에 마흔 줄로 들어 있었다.
/// 화면을 띄우지 않고는 볼 수 없어 한 줄도 테스트가 안 돌았다. 하는 일은
/// 그대로 옮겼다 — 실려 온 칸만 바꾼다. 엔진 이름은 'elevenlabs'·'gemini'만
/// 알아듣고 나머지는 Google로 둔다(전에는 'gemini'도 Google이 됐다 — 서버의
/// 챗봇 답 꼴은 엔진 이름을 글로 받는다, 2026-12-03 고침).
void applyChatbotVoiceAction(TtsProvider tts, Map<String, dynamic>? data) {
  if (data == null) return;
  if (data['text'] != null) {
    tts.updateText(data['text'] as String);
  }
  if (data['language'] != null) {
    tts.updateLanguage(data['language'] as String);
  }
  if (data['provider'] != null) {
    final type = switch (data['provider']) {
      'elevenlabs' => TtsProviderType.elevenlabs,
      'gemini' => TtsProviderType.gemini,
      _ => TtsProviderType.google,
    };
    tts.updateProviderType(type);
  }
  if (data['voiceId'] != null) {
    tts.updateVoiceId(data['voiceId'] as String);
  }
}

/// 챗봇이 영상 탭으로 보낸 것을 영상 만들기 칸에 채운다(정리 잡 반복 395).
///
/// 장면(`prompt`)·화면 비율(`ratio`)·대사(`script`) 가운데 실려 온 것만 바꾼다.
void applyChatbotVideoAction(VideoProvider video, Map<String, dynamic>? data) {
  if (data == null) return;
  if (data['prompt'] != null) {
    video.updateScenePrompt(data['prompt'] as String);
  }
  if (data['ratio'] != null) {
    video.updateRatio(data['ratio'] as String);
  }
  if (data['script'] != null) {
    video.updateDialogue(data['script'] as String);
  }
}
