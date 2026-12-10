// TtsGenerationRepositoryImpl은 화면(tts_provider)과 서버 호출(TtsRemoteDataSource)
// 사이에서 값을 그대로 넘긴다. 하나라도 빠지면 조용히 기본값이 된다 —
// serverCharge가 빠지면 서버가 패롯을 깎지 않고, onCharged가 빠지면 깎인 수가
// 화면에 안 오며, 목소리·속도·높이가 빠지면 고른 것과 다른 소리가 난다.
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/features/content-studio/tts/data/data_sources/tts_remote_data_source.dart';
import 'package:parrokit/features/content-studio/tts/data/repositories/tts_generation_repository_impl.dart';
import 'package:parrokit/features/content-studio/tts/domain/repositories/tts_generation_repository.dart';

class _Remote extends TtsRemoteDataSource {
  Map<String, Object?>? generated;
  String? voicesLanguage;

  @override
  Future<String> generateTts({
    required String text,
    required String language,
    TtsProviderType provider = TtsProviderType.google,
    String? voiceId,
    String? modelId,
    double? speakingRate,
    double? pitch,
    ElevenLabsVoiceSettings? elevenLabsSettings,
    bool serverCharge = false,
    void Function(int chargedParrots)? onCharged,
  }) async {
    generated = {
      'text': text,
      'language': language,
      'provider': provider,
      'voiceId': voiceId,
      'modelId': modelId,
      'speakingRate': speakingRate,
      'pitch': pitch,
      'elevenLabsSettings': elevenLabsSettings,
      'serverCharge': serverCharge,
    };
    onCharged?.call(3);
    return '/tmp/voice.mp3';
  }

  @override
  Future<List<Map<String, dynamic>>> listVoices(String languageCode) async {
    voicesLanguage = languageCode;
    return [
      {'name': 'ko-KR-A'},
    ];
  }
}

void main() {
  test('만들기에 넘긴 값이 하나도 빠지지 않고 서버 호출까지 간다', () async {
    final remote = _Remote();
    final repo = TtsGenerationRepositoryImpl(remote);
    const settings = ElevenLabsVoiceSettings(stability: 0.4);
    int? charged;

    final path = await repo.generateTts(
      text: '안녕',
      language: 'ko-KR',
      provider: TtsProviderType.elevenlabs,
      voiceId: 'v1',
      modelId: 'm1',
      speakingRate: 1.25,
      pitch: -2,
      elevenLabsSettings: settings,
      serverCharge: true,
      onCharged: (n) => charged = n,
    );

    expect(path, '/tmp/voice.mp3');
    expect(remote.generated, {
      'text': '안녕',
      'language': 'ko-KR',
      'provider': TtsProviderType.elevenlabs,
      'voiceId': 'v1',
      'modelId': 'm1',
      'speakingRate': 1.25,
      'pitch': -2.0,
      'elevenLabsSettings': same(settings),
      'serverCharge': true,
    });
    expect(charged, 3, reason: '서버가 깎은 패롯 수가 화면까지 와야 한다');
  });

  test('목소리 목록은 고른 언어로 묻고 받은 그대로 돌려준다', () async {
    final remote = _Remote();
    final voices =
        await TtsGenerationRepositoryImpl(remote).listVoices('ja-JP');

    expect(remote.voicesLanguage, 'ja-JP');
    expect(voices, [
      {'name': 'ko-KR-A'},
    ]);
  });
}
