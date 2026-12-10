// 새 플레이어 엔진의 가로세로 비(정리 잡 반복 678).
//
// video_player와 같은 뜻으로 가로·세로를 다 알기 전에는 0(모름)을 준다
// (`width > 0 && height > 0`). 한쪽만 알려지는 때를 아무도 안 봐서 `||`로 바꿔도
// 통과했다 - 그러면 가로만 먼저 온 순간 16:9로 그려 틀이 한 번 튄다.
//
// 실행: flutter test test/features/collection/native_clip_engine_aspect_test.dart
import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/shared/player/native_player.dart';
import 'package:parrokit/features/collection/clip/player/presentation/engine/native_clip_player_engine.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late StreamController<dynamic> events;
  late NativeClipPlayerEngine engine;

  setUp(() async {
    events = StreamController<dynamic>.broadcast();
    const channel = MethodChannel('test/engine_aspect');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'create') return {'textureId': 1};
      return null;
    });
    engine = NativeClipPlayerEngine(
      player: NativePlayerController(
        channel: channel,
        eventsOf: (_) => events.stream,
      ),
    );
    await engine.open('/v.mp4');
  });

  tearDown(() => events.close());

  Future<void> report({int width = 0, int height = 0}) async {
    events.add({
      'event': 'state',
      'ready': true,
      'width': width,
      'height': height,
    });
    await pumpEventQueue();
  }

  test('가로·세로를 다 알 때만 비를 준다', () async {
    await report(width: 1080);
    expect(engine.aspectRatio, 0, reason: '가로만');
    await report(height: 1920);
    expect(engine.aspectRatio, 0, reason: '세로만');
    await report(width: 1080, height: 1920);
    expect(engine.aspectRatio, closeTo(1080 / 1920, 0.0001));
  });
}
