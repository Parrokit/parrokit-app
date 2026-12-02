// 클립 플레이어의 재생 제어: 재생·멈춤, 구간 넘기기, 모드·반복·자막·속도(정리 잡 반복 246).
//
// `playback_control_mixin.dart`는 테스트에서 한 줄도 돌지 않았다. 깨지면 구간
// 모드에서 엉뚱한 자리부터 틀거나 반복이 안 꺼지는데, 영상은 그대로 나와 조용하다.
//
// 가짜 창구로 부른 것만 적어 본다. 백그라운드 소리(`BgAudio`)를 부르는 길 —
// 백그라운드에서 재생·멈춤, 시크 끝의 소리 핸들러 맞추기 — 은 audio_service가
// 있어야 해서 이 파일에서 다루지 않는다(시크는 준비 안 됨 막기만 본다).
//
// 실행: flutter test test/features/player/playback_control_mixin_test.dart
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/data/local/app_database.dart';
import 'package:parrokit/features/collection/clip/player/domain/player_state.dart';
import 'package:parrokit/features/collection/clip/player/presentation/engine/clip_player_engine.dart';
import 'package:parrokit/features/collection/clip/player/presentation/view_model/playback_control_mixin.dart';

class _Engine extends ChangeNotifier implements ClipPlayerEngine {
  final calls = <String>[];
  bool ready = true;
  bool playing = false;
  Duration pos = Duration.zero;

  @override
  bool get keepsPlayingInBackground => true;
  @override
  bool get handlesClipRange => true;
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
      {double speed = 1.0, String title = ''}) async {}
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
      {Duration? clipBegin, Duration? clipEnd, bool loop = false}) async {}
  @override
  Future<void> close() async {}
  @override
  Widget surface() => const SizedBox();
  @override
  Future<void> dispose() async => super.dispose();
}

Segment _seg(int i, int start, int end) => Segment(
    id: i,
    clipId: 1,
    startMs: start,
    endMs: end,
    original: '',
    pron: '',
    trans: '');

class _Host extends ChangeNotifier with PlaybackControlMixin {
  _Host(this.engine);

  @override
  final _Engine engine;
  @override
  List<Segment> segments = [_seg(0, 1000, 2000), _seg(1, 3000, 4000)];
  @override
  bool isInitialized = true;
  @override
  bool isBackground = false;
  @override
  PlayScope scope = PlayScope.segment;
  @override
  bool loopSegment = false;
  @override
  double playbackRate = 1.0;
  @override
  int segIndex = 0;
  @override
  bool bgPlaying = false;
  @override
  bool showSubtitles = true;
  int syncs = 0;
  int notified = 0;

  @override
  Segment get currentSegment => segments[segIndex];
  @override
  Future<void> syncPlaybackRange() async => syncs++;
  @override
  set mutableSegIndex(int value) => segIndex = value;
  @override
  set mutableScope(PlayScope value) => scope = value;
  @override
  set mutableLoopSegment(bool value) => loopSegment = value;
  @override
  set mutableShowSubtitles(bool value) => showSubtitles = value;
  @override
  set mutablePlaybackRate(double value) => playbackRate = value;
  @override
  set mutableBgPlaying(bool value) => bgPlaying = value;

  @override
  void notifyListeners() {
    notified++;
    super.notifyListeners();
  }
}

void main() {
  late _Engine engine;
  late _Host host;
  setUp(() {
    engine = _Engine();
    host = _Host(engine);
  });

  group('재생·멈춤', () {
    test('구간 모드에서 구간 밖이면 구간 처음으로 가서 튼다', () async {
      engine.pos = const Duration(milliseconds: 2500);
      await host.playPause();
      expect(engine.calls, ['seek 1000', 'play']);
      expect(host.notified, 1);
    });

    test('구간 끝 자리도 밖이다', () async {
      engine.pos = const Duration(milliseconds: 2000);
      await host.playPause();
      expect(engine.calls, ['seek 1000', 'play']);
    });

    test('구간 안이면 그 자리에서 튼다', () async {
      engine.pos = const Duration(milliseconds: 1500);
      await host.playPause();
      expect(engine.calls, ['play']);
    });

    test('전체 모드는 자리를 안 옮긴다', () async {
      host.scope = PlayScope.full;
      engine.pos = const Duration(milliseconds: 9000);
      await host.playPause();
      expect(engine.calls, ['play']);
    });

    test('틀고 있으면 멈춘다', () async {
      engine.playing = true;
      await host.playPause();
      expect(engine.calls, ['pause']);
    });

    test('준비 안 됨·구간 없음·초기화 전이면 아무 일도 없다', () async {
      engine.ready = false;
      await host.playPause();
      engine.ready = true;
      host.segments = [];
      await host.playPause();
      host.segments = [_seg(0, 0, 1)];
      host.isInitialized = false;
      await host.playPause();
      expect(engine.calls, isEmpty);
      expect(host.notified, 0);
    });
  });

  group('구간 넘기기', () {
    test('다음은 다음 구간 처음으로, 멈춘 채면 멈춘 채로', () async {
      await host.nextSegment();
      expect(host.segIndex, 1);
      expect(engine.calls, ['seek 3000', 'pause']);
      expect(host.syncs, 1);
    });

    test('틀던 중이면 계속 튼다', () async {
      engine.playing = true;
      await host.nextSegment();
      expect(engine.calls, ['seek 3000', 'play']);
    });

    test('끝에서 다음, 처음에서 이전은 제자리 처음으로', () async {
      host.segIndex = 1;
      await host.nextSegment();
      expect(host.segIndex, 1);
      host.segIndex = 0;
      await host.prevSegment();
      expect(host.segIndex, 0);
      expect(engine.calls, ['seek 3000', 'pause', 'seek 1000', 'pause']);
    });

    test('바로 틀기를 고르면 튼다', () async {
      await host.jumpToSegment(1, autoplay: true);
      expect(engine.calls, ['seek 3000', 'play']);
    });

    test('백그라운드거나 준비 안 됐으면 넘기지 않는다', () async {
      host.isBackground = true;
      await host.nextSegment();
      await host.prevSegment();
      await host.jumpToSegment(1);
      host.isBackground = false;
      engine.ready = false;
      await host.jumpToSegment(1);
      expect(host.segIndex, 0);
      expect(engine.calls, isEmpty);
    });
  });

  test('자리로 구간 찾기: 끝은 들지 않고, 사이는 없다', () {
    expect(host.indexForPosition(const Duration(milliseconds: 1000)), 0);
    expect(host.indexForPosition(const Duration(milliseconds: 1999)), 0);
    expect(host.indexForPosition(const Duration(milliseconds: 2000)), isNull);
    expect(host.indexForPosition(const Duration(milliseconds: 3500)), 1);
    expect(host.indexForPosition(Duration.zero), isNull);
  });

  test('시크: 준비 안 됐으면 아무 일도 없다', () async {
    engine.ready = false;
    await host.seekTo(const Duration(seconds: 1));
    expect(engine.calls, isEmpty);
  });

  group('모드', () {
    test('전체 → 구간: 구간 밖이면 처음으로, 반복 끄고 구간 모드', () async {
      host.scope = PlayScope.full;
      engine.pos = const Duration(milliseconds: 5000);
      await host.toggleScope();
      expect(host.scope, PlayScope.segment);
      expect(engine.calls, ['seek 1000', 'looping false']);
      expect(host.syncs, 1);
    });

    test('전체 → 구간: 구간 안이면 자리 그대로', () async {
      host.scope = PlayScope.full;
      engine.pos = const Duration(milliseconds: 1500);
      await host.toggleScope();
      expect(engine.calls, ['looping false']);
    });

    test('구간 → 전체: 반복 설정을 영상 반복에 싣는다', () async {
      host.loopSegment = true;
      await host.toggleScope();
      expect(host.scope, PlayScope.full);
      expect(engine.calls, ['looping true']);
    });
  });

  group('반복·자막·속도', () {
    test('반복은 전체 모드일 때만 영상 반복을 켠다', () async {
      await host.toggleLoop();
      expect(host.loopSegment, isTrue);
      host.scope = PlayScope.full;
      await host.toggleLoop();
      await host.toggleLoop();
      expect(engine.calls, ['looping false', 'looping false', 'looping true']);
      expect(host.syncs, 3);
    });

    test('자막을 켜고 끈다, 백그라운드에서는 그대로', () {
      host.toggleSubtitles();
      expect(host.showSubtitles, isFalse);
      host.isBackground = true;
      host.toggleSubtitles();
      expect(host.showSubtitles, isFalse);
    });

    test('속도를 적고 창구에 알린다, 준비 안 됐으면 그대로', () async {
      await host.setPlaybackRate(1.5);
      expect(host.playbackRate, 1.5);
      engine.ready = false;
      await host.setPlaybackRate(0.5);
      expect(host.playbackRate, 1.5);
      expect(engine.calls, ['speed 1.5']);
    });

    test('백그라운드에서는 모드·반복을 안 바꾼다', () async {
      host.isBackground = true;
      await host.toggleScope();
      await host.toggleLoop();
      expect(host.scope, PlayScope.segment);
      expect(host.loopSegment, isFalse);
      expect(engine.calls, isEmpty);
    });
  });
}
