// 클립 플레이어 ViewModel: 설정 기억, 못 여는 클립, 화면 쪽 구간 지키기(정리 잡 반복 247).
//
// 재사용·dispose 테스트가 '다시 읽느냐'만 봤다. 여기서는 그 밖을 본다.
//
// - 처음 열 때 기기에 기억한 설정(전체 재생·반복·자막·속도·한 줄씩 멈춤)을 따른다
// - 바꾸면 기기에 기억한다(다음에 열 때 그대로)
// - 클립이 없으면 '찾을 수 없어요', 읽다 넘어지면 원문 대신 풀어 쓴 말
// - 제목이 비면 '재생'
// - 구간을 **직접 다루지 않는** 플레이어(옛 video_player)면 화면이 0.2초마다
//   보며 구간 끝에서 되돌리거나 멈춘다. 새 플레이어면 손대지 않는다
// - 전체 재생에서는 자리에 맞춰 지금 구간이 따라가고, 한 줄씩 멈춤이면 줄 끝에서 멈춘다
//
// 실행: flutter test test/features/player/clip_player_view_model_state_test.dart
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/app/config/app_config.dart';
import 'package:parrokit/core/state/provider/clip_provider.dart';
import 'package:parrokit/data/local/app_database.dart';
import 'package:parrokit/data/models/clip_view.dart';
import 'package:parrokit/features/collection/clip/player/domain/player_state.dart';
import 'package:parrokit/features/collection/clip/player/presentation/clip_player_view_model.dart';
import 'package:parrokit/features/collection/clip/player/presentation/engine/clip_player_engine.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Engine extends ChangeNotifier implements ClipPlayerEngine {
  final calls = <String>[];
  bool ready = true;
  bool playing = false;
  bool clipRange = false;
  Duration pos = Duration.zero;

  @override
  bool get keepsPlayingInBackground => true;
  @override
  bool get handlesClipRange => clipRange;
  @override
  bool get isReady => ready;
  @override
  bool get isPlaying => playing;
  @override
  Duration get position => pos;
  @override
  Duration get duration => const Duration(seconds: 10);
  @override
  double get aspectRatio => 16 / 9;
  @override
  Size get size => const Size(1280, 720);
  @override
  String get title => '';
  @override
  Future<void> open(String absolutePath,
      {double speed = 1.0, String title = ''}) async {
    calls.add('open speed=$speed title=$title');
  }

  @override
  Future<void> play() async {
    calls.add('play');
    playing = true;
  }

  @override
  Future<void> pause() async {
    calls.add('pause');
    playing = false;
  }

  @override
  Future<void> seekTo(Duration position) async =>
      calls.add('seek ${position.inMilliseconds}');
  @override
  Future<void> setSpeed(double speed) async => calls.add('speed $speed');
  @override
  Future<void> setLooping(bool value) async => calls.add('looping $value');
  @override
  Future<void> setRange(
          {Duration? clipBegin, Duration? clipEnd, bool loop = false}) async =>
      calls.add('range');
  @override
  Future<void> close() async {}
  @override
  Widget surface() => const SizedBox();
  @override
  Future<void> dispose() async => super.dispose();
}

class _Throwing extends ClipProvider {
  _Throwing(super.db);
  @override
  Future<ClipView?> fetchClipById(int clipId) async =>
      throw StateError('Bad state: sqlite internal');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late String videoPath;
  late AppDatabase db;

  // AppConfig는 앱 전체가 나눠 쓰는 값이다. 테스트마다 처음으로 되돌린다.
  void resetConfig() {
    AppConfig.playWholeClip = false;
    AppConfig.loopSegment = false;
    AppConfig.showSubtitles = true;
    AppConfig.defaultPlaybackRate = 1.0;
    AppConfig.pauseEachLine = false;
  }

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    resetConfig();
    final file =
        File('${Directory.systemTemp.path}/parrokit_vm_state_test.mp4');
    file.writeAsBytesSync(<int>[0]);
    videoPath = file.path;
    db = AppDatabase.withExecutor(NativeDatabase.memory());
  });
  tearDown(() async {
    resetConfig();
    await db.close();
  });

  Future<int> seed({String title = '여행'}) async {
    final clipId = await db.into(db.clips).insert(ClipsCompanion.insert(
          title: title,
          filePath: videoPath,
          durationMs: 10000,
          collectionId: const Value(null),
        ));
    for (final (s, e) in [(1000, 2000), (3000, 4000)]) {
      await db.into(db.segments).insert(SegmentsCompanion.insert(
          clipId: clipId,
          startMs: s,
          endMs: e,
          original: '',
          pron: '',
          trans: ''));
    }
    return clipId;
  }

  Future<ClipPlayerViewModel> open(_Engine engine, int clipId,
      {ClipProvider? provider}) async {
    final vm = ClipPlayerViewModel(
        clipId: clipId,
        clipProvider: provider ?? ClipProvider(db),
        engine: engine);
    addTearDown(vm.dispose);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    return vm;
  }

  group('설정', () {
    test('처음 열 때 기억한 설정을 따른다', () async {
      AppConfig.playWholeClip = true;
      AppConfig.loopSegment = true;
      AppConfig.showSubtitles = false;
      AppConfig.defaultPlaybackRate = 0.75;
      AppConfig.pauseEachLine = true;
      final engine = _Engine();
      final vm = await open(engine, await seed());
      expect(vm.scope, PlayScope.full);
      expect(vm.loopSegment, isTrue);
      expect(vm.showSubtitles, isFalse);
      expect(vm.playbackRate, 0.75);
      expect(vm.pauseEachLine, isTrue);
      expect(engine.calls.first, 'open speed=0.75 title=여행');
    });

    test('바꾸면 기기에 기억한다', () async {
      final vm = await open(_Engine(), await seed());
      await vm.toggleScope();
      await vm.toggleLoop();
      vm.toggleSubtitles();
      await vm.setPlaybackRate(1.25);
      vm.togglePauseEachLine();
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(AppConfig.playWholeClip, isTrue);
      expect(AppConfig.loopSegment, isTrue);
      expect(AppConfig.showSubtitles, isFalse);
      expect(AppConfig.defaultPlaybackRate, 1.25);
      expect(AppConfig.pauseEachLine, isTrue);
      final prefs = await SharedPreferences.getInstance();
      // 저장 이름이 값 이름과 다르다(segmentLoop = 전체 재생, repeatAll = 반복).
      // 바꾸면 이미 기억한 설정을 잃는다 — 지금 이름 그대로 둔다.
      expect(prefs.getBool('segmentLoop'), isTrue);
      expect(prefs.getBool('repeatAll'), isTrue);
      expect(prefs.getBool('showSubtitles'), isFalse);
      expect(prefs.getDouble('defaultPlaybackRate'), 1.25);
      expect(prefs.getBool('pauseEachLine'), isTrue);
    });

    test('모드만 바꿔도 기억한다', () async {
      final vm = await open(_Engine(), await seed());
      await vm.toggleScope();
      await Future<void>.delayed(const Duration(milliseconds: 20));
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('segmentLoop'), isTrue);
    });

    test('두 번 뒤집으면 처음 값으로 기억한다', () async {
      final vm = await open(_Engine(), await seed());
      await vm.toggleLoop();
      await vm.toggleLoop();
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(AppConfig.loopSegment, isFalse);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('repeatAll'), isFalse);
    });
  });

  group('여는 길', () {
    test('열리면 첫 구간 처음으로 가고 제목을 단다', () async {
      final engine = _Engine();
      final vm = await open(engine, await seed());
      expect(vm.isLoading, isFalse);
      expect(vm.isInitialized, isTrue);
      expect(vm.appBarTitle, '여행');
      expect(vm.segments, hasLength(2));
      expect(vm.clip?.title, '여행');
      expect(engine.calls, contains('seek 1000'));
    });

    test('제목이 비면 재생', () async {
      final vm = await open(_Engine(), await seed(title: ''));
      expect(vm.appBarTitle, '재생');
    });

    test('클립이 없으면 찾을 수 없다고 하고 비운다', () async {
      final vm = await open(_Engine(), 999);
      expect(vm.errorMessage, '클립을 찾을 수 없어요.');
      expect(vm.isLoading, isFalse);
      expect(vm.isInitialized, isFalse);
      expect(vm.clip, isNull);
      expect(vm.segments, isEmpty);
    });

    test('읽다 넘어지면 원문 대신 풀어 쓴 말', () async {
      final vm = await open(_Engine(), 1, provider: _Throwing(db));
      expect(vm.errorMessage, isNot(contains('sqlite')));
      expect(vm.errorMessage, contains('클립을 열지 못했어요'));
      expect(vm.isLoading, isFalse);
      expect(vm.clip, isNull);
    });
  });

  group('화면 쪽 구간 지키기(구간을 직접 다루지 않는 플레이어)', () {
    test('끝을 지나면 반복이면 처음으로 가서 튼다', () async {
      AppConfig.loopSegment = true;
      final engine = _Engine();
      await open(engine, await seed());
      engine.calls.clear();
      engine.pos = const Duration(milliseconds: 2000);
      engine.notifyListeners();
      expect(engine.calls, ['seek 1000', 'play']);
    });

    test('반복이 아니면 끝에서 멈추고 끝 자리에 둔다', () async {
      final engine = _Engine();
      await open(engine, await seed());
      engine.calls.clear();
      engine.pos = const Duration(milliseconds: 2100);
      engine.notifyListeners();
      expect(engine.calls, ['pause', 'seek 2000']);
    });

    test('틀던 중 처음보다 앞이면 처음으로, 멈춰 있으면 그대로', () async {
      final engine = _Engine();
      await open(engine, await seed());
      engine.calls.clear();
      engine.pos = const Duration(milliseconds: 500);
      engine.notifyListeners();
      expect(engine.calls, isEmpty);
      engine.playing = true;
      engine.notifyListeners();
      expect(engine.calls, ['seek 1000']);
    });

    test('구간 안이면 손대지 않는다', () async {
      final engine = _Engine();
      await open(engine, await seed());
      engine.calls.clear();
      engine.playing = true;
      engine.pos = const Duration(milliseconds: 1500);
      engine.notifyListeners();
      expect(engine.calls, isEmpty);
    });

    test('구간을 직접 다루는 플레이어면 끝을 지나도 손대지 않는다', () async {
      final engine = _Engine()..clipRange = true;
      await open(engine, await seed());
      engine.calls.clear();
      engine.pos = const Duration(milliseconds: 2500);
      engine.notifyListeners();
      expect(engine.calls, isEmpty);
    });
  });

  group('전체 재생', () {
    test('자리에 맞춰 지금 구간이 따라간다', () async {
      AppConfig.playWholeClip = true;
      final engine = _Engine();
      final vm = await open(engine, await seed());
      engine.pos = const Duration(milliseconds: 3500);
      engine.notifyListeners();
      expect(vm.segIndex, 1);
      // 구간 사이에서는 그대로 둔다.
      engine.pos = const Duration(milliseconds: 4500);
      engine.notifyListeners();
      expect(vm.segIndex, 1);
    });

    test('한 줄씩 멈춤이면 틀던 줄 끝에서 멈춘다', () async {
      AppConfig.playWholeClip = true;
      AppConfig.pauseEachLine = true;
      final engine = _Engine();
      await open(engine, await seed());
      engine.calls.clear();
      engine.playing = true;
      engine.pos = const Duration(milliseconds: 1500);
      engine.notifyListeners();
      engine.pos = const Duration(milliseconds: 2050);
      engine.notifyListeners();
      expect(engine.calls, ['pause']);
    });

    test('한 줄씩 멈춤이 꺼져 있으면 멈추지 않는다', () async {
      AppConfig.playWholeClip = true;
      final engine = _Engine();
      await open(engine, await seed());
      engine.calls.clear();
      engine.playing = true;
      engine.pos = const Duration(milliseconds: 1500);
      engine.notifyListeners();
      engine.pos = const Duration(milliseconds: 2050);
      engine.notifyListeners();
      expect(engine.calls, isEmpty);
    });
  });

  test('스스로 이어 가는 플레이어면 앱을 내려도 소리 전용으로 안 넘긴다', () async {
    final engine = _Engine()..playing = true;
    final vm = await open(engine, await seed());
    engine.calls.clear();
    await vm.handleAppLifecycleChange(AppLifecycleState.paused);
    expect(vm.isBackground, isFalse);
    expect(engine.calls, isEmpty);
  });
}
