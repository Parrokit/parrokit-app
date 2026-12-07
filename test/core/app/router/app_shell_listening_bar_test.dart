// 앱 껍데기의 '듣는 중' 줄(정리 잡 반복 649).
//
// 새 플레이어로 듣는 중이면 탭 화면에서는 줄을 띄우고, 플레이어 화면에서는
// 띄우지 않는다(`held.isActive && !onPlayer`). 껍데기를 그려 보는 테스트가 없어서
// `&&`를 `||`로 바꿔도 통과했다 - 그러면 아무것도 안 듣는데 탭 화면에서
// `held.clipId!`로 넘어지고, 플레이어 화면에 줄이 겹친다.
//
// 실행: flutter test test/core/app/router/app_shell_listening_bar_test.dart
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:parrokit/core/app/router/app_shell.dart';
import 'package:parrokit/core/shared/player/native_player.dart';
import 'package:parrokit/core/state/provider/background_playback_provider.dart';
import 'package:parrokit/core/state/provider/clip_playback_holder.dart';
import 'package:parrokit/features/collection/clip/player/presentation/engine/native_clip_player_engine.dart';
import 'package:parrokit/features/collection/clip/player/presentation/widgets/listening_bar.dart';
import 'package:provider/provider.dart';

void main() {
  late StreamController<dynamic> events;
  late ClipPlaybackHolder holder;
  late BackgroundPlaybackProvider background;

  NativeClipPlayerEngine makeEngine() {
    const channel = MethodChannel('test/shell_player');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'create') return {'textureId': 1};
      return null;
    });
    return NativeClipPlayerEngine(
      player: NativePlayerController(
        channel: channel,
        eventsOf: (_) => events.stream,
      ),
    );
  }

  setUp(() {
    events = StreamController<dynamic>.broadcast();
    holder = ClipPlaybackHolder(engineOf: makeEngine);
    background = BackgroundPlaybackProvider();
  });

  tearDown(() async {
    holder.dispose();
    background.dispose();
    await events.close();
  });

  /// 한 번 틀어서 '듣는 중'으로 만든다.
  Future<void> startListening() async {
    final opened = holder.engineFor(clipId: 7, title: '카페에서');
    await opened.engine.open('/v.mp4', title: '카페에서');
    events.add({'event': 'state', 'ready': true, 'playing': true});
    await pumpEventQueue();
  }

  Future<void> showShellAt(WidgetTester tester, String location) async {
    final router = GoRouter(initialLocation: location, routes: [
      ShellRoute(
        builder: (_, __, child) => AppShell(child: child),
        routes: [
          GoRoute(path: '/home', builder: (_, __) => const SizedBox()),
          GoRoute(path: '/clips/play', builder: (_, __) => const SizedBox()),
        ],
      ),
    ]);
    addTearDown(router.dispose);
    await tester.pumpWidget(MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: holder),
        ChangeNotifierProvider.value(value: background),
      ],
      child: MaterialApp.router(routerConfig: router),
    ));
    await tester.pump();
  }

  testWidgets('아무것도 안 들으면 탭 화면에 줄이 없다', (tester) async {
    await showShellAt(tester, '/home');
    expect(tester.takeException(), isNull);
    expect(find.byType(ListeningBar), findsNothing);
  });

  testWidgets('듣는 중이면 탭 화면에 줄을 띄운다', (tester) async {
    await tester.runAsync(startListening);
    expect(holder.isActive, isTrue);
    await showShellAt(tester, '/home');
    expect(find.byType(ListeningBar), findsOneWidget);
    expect(find.text('카페에서'), findsOneWidget);
  });

  testWidgets('듣는 중이어도 플레이어 화면에는 줄을 띄우지 않는다', (tester) async {
    await tester.runAsync(startListening);
    await showShellAt(tester, '/clips/play?clipId=7');
    expect(find.byType(ListeningBar), findsNothing);
  });
}
