// ElevenLabs 목소리 목록 세션 캐시(정리 잡 반복 281).
//
// `TtsVoiceCache`(11줄 모두 안 돎)는 목소리 고르는 시트를 열 때마다 서버를 부르지 않게 한 번 받은
// 목록을 앱이 켜져 있는 동안 들고 있다. 틀리면 시트를 열 때마다 서버를 부르거나(느리고 요금),
// 한 번 실패한 뒤로 영영 빈 목록을 보인다.
//
// 하나뿐인 객체라 테스트끼리 상태가 이어진다. 그래서 한 흐름으로 묶는다:
// - 하나뿐이다
// - 서버가 넘어지면 그대로 던지고 **들고 있지 않는다**(다음에 다시 묻는다)
// - 받으면 목소리로 바꿔 들고 있고, 다음부터는 서버를 부르지 않는다
//
// 실행: flutter test test/features/content_studio/tts_voice_cache_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/features/content-studio/tts/data/data_sources/tts_remote_data_source.dart';
import 'package:parrokit/features/content-studio/tts/data/repositories/tts_voice_cache.dart';

class _Remote extends TtsRemoteDataSource {
  int calls = 0;
  bool fail = false;

  @override
  Future<List<Map<String, dynamic>>> listElevenLabsVoices() async {
    calls++;
    if (fail) throw StateError('server down');
    return [
      {
        'voice_id': 'v1',
        'name': 'Rachel',
        'category': 'premade',
        'labels': {'accent': 'american'},
      },
      {'voice_id': 'v2', 'name': 'Kenji'},
    ];
  }
}

void main() {
  test('하나뿐이다', () {
    expect(identical(TtsVoiceCache(), TtsVoiceCache()), isTrue);
  });

  test('넘어지면 던지고 안 들고 있다가, 받으면 들고 있고 다시 안 부른다', () async {
    final cache = TtsVoiceCache();
    final remote = _Remote()..fail = true;

    expect(cache.elevenLabsVoices, isNull);
    await expectLater(
        cache.fetchElevenLabsVoicesIfNeeded(remote), throwsStateError);
    expect(cache.elevenLabsVoices, isNull, reason: '실패는 들고 있지 않는다');

    remote.fail = false;
    final voices = await cache.fetchElevenLabsVoicesIfNeeded(remote);
    expect(voices.map((v) => v.id), ['v1', 'v2']);
    expect(voices.first.originLabel, '미국식');
    expect(remote.calls, 2);

    final again = await cache.fetchElevenLabsVoicesIfNeeded(remote);
    expect(identical(again, voices), isTrue);
    expect(remote.calls, 2, reason: '들고 있으면 서버를 부르지 않는다');
    expect(cache.elevenLabsVoices, same(voices));
  });
}
