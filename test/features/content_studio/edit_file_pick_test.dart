// 자막 만들기의 영상 고르기·지우기와 파형 셈(정리 잡 반복 235).
//
// `edit_file_mixin.dart`는 132줄 중 41줄만 돌았다. 고르기는 사진·파일 두 길이 같은
// 뒷일(`_afterPick`)을 하고, 오디오면 mp4로 바꾸되 **바꾸기 전 경로를 자동 자막용으로
// 남긴다**. 파형 셈(`waveformFromPcm`)은 private static이라 테스트로 부를 수 없어서
// 반복 235에서 위로 꺼냈다(셈은 그대로).
//
// 실행: flutter test test/features/content_studio/edit_file_pick_test.dart
import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/features/content-studio/captioning/data/ports/video_picker_port.dart';
import 'package:parrokit/features/content-studio/captioning/data/services/audio_to_video.dart';
import 'package:parrokit/features/content-studio/captioning/data/services/file_staging_service.dart';
import 'package:parrokit/features/content-studio/captioning/data/services/video_meta_service.dart';
import 'package:parrokit/features/content-studio/captioning/data/usecases/extract_duration_usecase.dart';
import 'package:parrokit/features/content-studio/captioning/data/usecases/extract_thumbnail_usecase.dart';
import 'package:parrokit/features/content-studio/captioning/data/usecases/pick_video_usecase.dart';
import 'package:parrokit/features/content-studio/captioning/presentation/providers/mixins/edit_file_mixin.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

final _log = <String>[];

class _Staging extends FileStagingService {
  final staged = <String>{};
  @override
  Future<String> stageFromPath(String srcPath, {String? suggestedName}) async {
    _log.add('stage $srcPath');
    final path = '/staging/$suggestedName';
    staged.add(path);
    return path;
  }

  @override
  bool isInStaging(String path) => staged.contains(path);

  @override
  Future<void> discard(String stagedPath) async {
    _log.add('discard $stagedPath');
    staged.remove(stagedPath);
  }
}

class _Audio implements AudioToVideoService {
  Object? failWith;
  @override
  Future<String> ensureMp4(String path) async {
    _log.add('mp4 $path');
    if (failWith != null) throw failWith!;
    return path.endsWith('.mp3') ? path.replaceAll('.mp3', '.mp4') : path;
  }

  @override
  Future<String> convertToMp4(String mp3Path) => throw UnimplementedError();
}

class _Meta implements VideoMetaService {
  int? duration = 4200;
  @override
  Future<Uint8List?> thumbnail(String path) async {
    _log.add('thumb $path');
    return Uint8List.fromList([1, 2, 3]);
  }

  @override
  Future<int?> durationMs(String path) async {
    _log.add('duration $path');
    return duration;
  }
}

class _Picker implements VideoPickerPort {
  _Picker(this.name);
  final String name;
  PickedVideo? next;
  @override
  Future<PickedVideo?> pick(PickSource from) async {
    _log.add('pick $name');
    return next;
  }
}

class _Paths extends PathProviderPlatform with MockPlatformInterfaceMixin {
  _Paths(this.dir);
  final String dir;
  @override
  Future<String?> getTemporaryPath() async => dir;
  @override
  Future<String?> getApplicationDocumentsPath() async => dir;
}

class _Vm extends ChangeNotifier with EditFileMixin {
  _Vm(this.staging, this.audioToVideo, this.meta, this.files, this.gallery);
  @override
  final FileStagingService staging;
  @override
  final AudioToVideoService audioToVideo;
  final _Meta meta;
  final _Picker files;
  final _Picker gallery;
  @override
  late final ExtractThumbnailUseCase extractThumb =
      ExtractThumbnailUseCase(meta);
  @override
  late final ExtractDurationUseCase extractDuration =
      ExtractDurationUseCase(meta);
  @override
  late final PickVideoUseCase pickVideo =
      PickVideoUseCase(files: files, gallery: gallery);
  @override
  final TextEditingController durationCtl = TextEditingController();

  /// 알림은 provider 쪽 showToast로 낸다(반복 489). 받은 것을 적는다.
  final toasts = <String>[];
  @override
  void showToast(String msg) => toasts.add(msg);
}

PickedVideo _picked(String path, String name) => PickedVideo(
    path: path, platformFile: PlatformFile(name: name, size: 99, path: path));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _Staging staging;
  late _Audio audio;
  late _Meta meta;
  late _Picker files;
  late _Picker gallery;
  late _Vm vm;

  setUp(() {
    _log.clear();
    PathProviderPlatform.instance =
        _Paths(Directory.systemTemp.createTempSync('edit_file').path);
    staging = _Staging();
    audio = _Audio();
    meta = _Meta();
    files = _Picker('files');
    gallery = _Picker('gallery');
    vm = _Vm(staging, audio, meta, files, gallery);
  });

  group('고르기', () {
    test('안 고르면 아무것도 안 한다', () async {
      await vm.pickFromSandbox();
      expect(_log, ['pick files']);
      expect(vm.picked, isNull);
    });

    test('파일에서 고르면 옮겨 두고, 그 경로로 그림·길이를 읽어 칸에 적는다', () async {
      files.next = _picked('/raw/a.mp4', 'a.mp4');
      final loading = <bool>[];
      vm.addListener(() => loading.add(vm.isVideoLoading));
      await vm.pickFromSandbox();
      expect(_log.take(5), [
        'pick files',
        'stage /raw/a.mp4',
        'mp4 /staging/a.mp4',
        'thumb /staging/a.mp4',
        'duration /staging/a.mp4',
      ]);
      expect(vm.picked?.path, '/staging/a.mp4');
      expect(vm.picked?.name, 'a.mp4');
      expect(vm.thumb, [1, 2, 3]);
      expect(vm.durationCtl.text, '4200');
      expect(loading.first, isTrue);
      expect(vm.isVideoLoading, isFalse);
    });

    test('사진에서 고르면 사진 쪽을 부른다', () async {
      gallery.next = _picked('/photos/b.mov', 'b.mov');
      await vm.pickFromPhotos();
      expect(_log.first, 'pick gallery');
      expect(vm.picked?.path, '/staging/b.mov');
    });

    test('오디오는 mp4로 바꿔 쓰되, 바꾸기 전 경로를 자동 자막용으로 남긴다', () async {
      files.next = _picked('/raw/s.mp3', 's.mp3');
      await vm.pickFromSandbox();
      expect(vm.picked?.path, '/staging/s.mp4');
      expect(vm.originalStagedPath, '/staging/s.mp3');
    });

    test('길이를 못 읽으면 칸을 그대로 둔다', () async {
      meta.duration = null;
      vm.durationCtl.text = '123';
      files.next = _picked('/raw/a.mp4', 'a.mp4');
      await vm.pickFromSandbox();
      expect(vm.durationCtl.text, '123');
    });

    test('mp4로 못 바꾸면 고른 것이 없고 로딩을 끈다', () async {
      audio.failWith = Exception('ffmpeg');
      files.next = _picked('/raw/s.mp3', 's.mp3');
      await vm.pickFromSandbox();
      expect(vm.picked, isNull);
      expect(vm.isVideoLoading, isFalse);
      expect(_log.where((l) => l.startsWith('thumb')), isEmpty);
      expect(vm.toasts, ['오디오 파일을 열지 못했어요. 다른 파일로 다시 시도해 주세요.']);
    });
  });

  // 반복 722: 파형 뽑기가 넘어지면(테스트에선 ffmpeg 플러그인이 없다) 자기가
  // 마지막 요청일 때 로딩을 끈다(`requestId != _waveformRequestId`면 그만).
  // `==`로 바꿔도 통과했다. 그러면 파형 자리가 영영 도는 채로 남는다.
  group('파형 뽑기', () {
    test('뽑지 못하면 파형 없이 로딩을 끈다', () async {
      files.next = _picked('/raw/a.mp4', 'a.mp4');
      final loading = <bool>[];
      vm.addListener(() => loading.add(vm.waveformLoading));
      await vm.pickFromSandbox();
      // 임시 폴더·파일 지우기가 진짜 입출력이라, 전체 테스트를 함께 돌리면
      // 한 번 비우는 것으로는 모자랄 때가 있다. 끝날 때까지(최대 2초) 기다린다.
      for (var i = 0; i < 200 && vm.waveformLoading; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }

      expect(loading, contains(true));
      expect(vm.waveformLoading, isFalse);
      expect(vm.waveformData, isNull);
    });
  });

  group('지우기', () {
    test('고른 것과 그림·파형을 비우고, 옮겨 둔 파일이면 버린다', () async {
      files.next = _picked('/raw/a.mp4', 'a.mp4');
      await vm.pickFromSandbox();
      vm.removePicked();
      expect(vm.picked, isNull);
      expect(vm.thumb, isNull);
      expect(vm.originalStagedPath, isNull);
      expect(vm.waveformData, isNull);
      expect(vm.waveformLoading, isFalse);
      expect(_log.last, 'discard /staging/a.mp4');
    });

    test('옮겨 둔 곳 밖의 파일(예전 클립)은 버리지 않는다', () async {
      final dir = Directory.systemTemp.createTempSync('existing');
      final file = File('${dir.path}/old.mp4')..writeAsBytesSync([0]);
      await vm.setExistingFile(file.path);
      vm.removePicked();
      expect(_log.where((l) => l.startsWith('discard')), isEmpty);
      expect(file.existsSync(), isTrue);
    });
  });

  group('파형 셈', () {
    Uint8List pcm(List<int> samples) {
      final data = ByteData(samples.length * 2);
      for (var i = 0; i < samples.length; i++) {
        data.setInt16(i * 2, samples[i], Endian.little);
      }
      return data.buffer.asUint8List();
    }

    test('비었거나 한 바이트뿐이면 빈 목록', () {
      expect(waveformFromPcm(Uint8List(0)), isEmpty);
      expect(waveformFromPcm(Uint8List(1)), isEmpty);
    });

    test('160샘플마다 한 점, 가장 큰 점이 1', () {
      final loud = List.filled(160, 1000);
      final quiet = List.filled(160, 500);
      final data = waveformFromPcm(pcm([...loud, ...quiet, 1000]));
      expect(data, hasLength(3));
      expect(data[0], 1.0);
      expect(data[1], closeTo(0.25, 1e-9), reason: '제곱 평균이라 절반 소리는 1/4');
      expect(data[2], 1.0, reason: '마지막 조각은 남은 샘플만으로 센다');
    });

    test('소리가 전혀 없으면 모두 0, 음수 샘플도 크기로 센다', () {
      expect(waveformFromPcm(pcm(List.filled(320, 0))), [0.0, 0.0]);
      final data = waveformFromPcm(
          pcm([...List.filled(160, -800), ...List.filled(160, 800)]));
      expect(data, [1.0, 1.0]);
    });
  });
}
