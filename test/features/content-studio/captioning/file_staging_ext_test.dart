// 임시로 옮겨 둘 영상의 확장자 고르기(정리 잡 반복 527).
//
// 옮기기·최종 저장·쓸기는 `file_staging_service_test`가 본다. 남은 것은
// 확장자: 넘겨받은 이름(사진첩이 주는 원래 이름)을 먼저 보고, 없으면 원본
// 길, 둘 다 없으면 '.mp4'. 확장자가 틀리면 플레이어가 형식을 잘못 짚는다.
// 최종 저장은 임시 파일의 확장자를 그대로 잇는다.
//
// 실행: flutter test test/features/content-studio/captioning/file_staging_ext_test.dart
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/features/content-studio/captioning/data/services/file_staging_service.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class _Paths extends PathProviderPlatform with MockPlatformInterfaceMixin {
  _Paths(this.root);
  final Directory root;
  @override
  Future<String?> getTemporaryPath() async => '${root.path}/tmp';
  @override
  Future<String?> getApplicationDocumentsPath() async => '${root.path}/docs';
}

void main() {
  late Directory root;
  late FileStagingService service;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('staging_ext');
    await Directory('${root.path}/tmp').create(recursive: true);
    await Directory('${root.path}/docs').create(recursive: true);
    await Directory('${root.path}/src').create(recursive: true);
    PathProviderPlatform.instance = _Paths(root);
    service = FileStagingService();
  });

  tearDown(() async {
    if (await root.exists()) await root.delete(recursive: true);
  });

  Future<String> source(String name) async {
    final file = File('${root.path}/src/$name');
    await file.writeAsBytes([1, 2, 3]);
    return file.path;
  }

  String ext(String path) => path.substring(path.lastIndexOf('.'));

  test('넘겨받은 이름의 확장자를 먼저 쓴다', () async {
    final staged = await service.stageFromPath(await source('picked.tmp'),
        suggestedName: 'IMG_0001.MOV');
    expect(ext(staged), '.MOV');
  });

  test('넘겨받은 이름에 확장자가 없으면 원본 길의 것을', () async {
    final staged = await service.stageFromPath(await source('clip.webm'),
        suggestedName: '이름만');
    expect(ext(staged), '.webm');
    final noSuggestion = await service.stageFromPath(await source('clip2.mkv'));
    expect(ext(noSuggestion), '.mkv');
  });

  test('둘 다 없으면 .mp4', () async {
    final staged = await service.stageFromPath(await source('noext'));
    expect(ext(staged), '.mp4');
  });

  test('최종 저장은 임시 파일의 확장자를 잇는다', () async {
    final staged = await service.stageFromPath(await source('a.mov'));
    final saved = await service.finalize(staged);
    expect(saved, startsWith('videos/'));
    expect(ext(saved), '.mov');
  });

  // 지금 동작(반복 527 노트, 결함 후보 - 사용자 몫): 확장자를 **길 전체**의
  // 마지막 점에서 자른다. 파일 이름에 확장자가 없고 폴더 이름에 점이 있으면
  // ('…/Inbox.v2/clip') 폴더 뒤 글('.v2/clip')을 확장자로 붙여, 없는 하위
  // 폴더에 쓰려다 터진다. 넘겨받은 이름(사진첩의 원래 이름)에 확장자가 있으면
  // 그쪽을 먼저 써서 겪지 않는다.
  test('지금 동작: 점 든 폴더 아래 확장자 없는 파일은 옮기다 터진다', () async {
    final dir = Directory('${root.path}/src/Inbox.v2')..createSync();
    final file = File('${dir.path}/clip')..writeAsBytesSync([1]);
    await expectLater(
        service.stageFromPath(file.path), throwsA(isA<FileSystemException>()));
    // 넘겨받은 이름에 확장자가 있으면 괜찮다.
    final ok =
        await service.stageFromPath(file.path, suggestedName: 'clip.mp4');
    expect(ext(ok), '.mp4');
  });
}
