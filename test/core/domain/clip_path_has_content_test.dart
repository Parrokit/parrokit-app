// 저장해 둔 경로의 파일이 있고 비어 있지 않은지(정리 잡 반복 327).
//
// '절대 경로로 풀기 → 파일 열기 → 있고 비어 있지 않은지 보기' 세 줄이 파일
// 동기화·목록 항목·썸네일 일곱 자리에 따로 있었다. 받아 둔 영상·썸네일을
// 다시 쓸지 정하는 자리다.
//
// 실행: flutter test test/core/domain/clip_path_has_content_test.dart
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/domain/collection_clip/data/utils/clip_path_utils.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class _PathProvider extends PathProviderPlatform
    with MockPlatformInterfaceMixin {
  _PathProvider(this.docs);
  final String docs;
  @override
  Future<String?> getApplicationDocumentsPath() async => docs;
}

void main() {
  late Directory docs;

  setUp(() async {
    docs = await Directory.systemTemp.createTemp('clip_path');
    PathProviderPlatform.instance = _PathProvider(docs.path);
  });
  tearDown(() => docs.delete(recursive: true));

  Future<void> put(String rel, List<int> bytes) async {
    final f = File('${docs.path}/$rel');
    await f.parent.create(recursive: true);
    await f.writeAsBytes(bytes);
  }

  test('상대 경로는 앱 폴더에서 찾는다: 있고 내용이 있으면 참', () async {
    await put('media/a.mp4', [1, 2, 3]);
    expect(await ClipPathUtils.hasContentAt('media/a.mp4'), isTrue);
  });

  test('없거나 0바이트면 거짓', () async {
    await put('media/empty.mp4', const []);
    expect(await ClipPathUtils.hasContentAt('media/empty.mp4'), isFalse);
    expect(await ClipPathUtils.hasContentAt('media/none.mp4'), isFalse);
  });

  test('절대 경로도 그대로 본다', () async {
    await put('media/b.mp4', [1]);
    expect(
        await ClipPathUtils.hasContentAt('${docs.path}/media/b.mp4'), isTrue);
  });

  test('일곱 자리가 이 함수를 쓰고 경로를 따로 풀어 보지 않는다', () {
    const dir = 'lib/core/domain/collection_clip/data/datasources';
    const uses = {
      '$dir/clip_file_sync_datasource.dart': 3,
      '$dir/clip_item_query_datasource.dart': 2,
      '$dir/clip_thumbnail_datasource.dart': 2,
    };
    uses.forEach((path, count) {
      final code = File(path).readAsStringSync();
      expect('ClipPathUtils.hasContentAt('.allMatches(code).length, count,
          reason: path);
    });
    // 목록 항목은 이제 파일을 직접 들지 않는다.
    expect(File('$dir/clip_item_query_datasource.dart').readAsStringSync(),
        isNot(contains('fileHasContent(')));
  });

  // 영상 확장자 맞추기(정리 잡 반복 861). 받아 둘 파일 이름을 정하는 자리다.
  // 묶는 테스트가 없어서 확장자를 모를 때의 `?? ''`을 `?? 'x'`로 바꿔도
  // 통과했다 - 그러면 확장자 없이 받은 영상이 '.mp4' 대신 '.x'로 저장된다.
  test('영상 확장자: 모르면 .mp4, 점이 없으면 붙이고, 앞뒤 빈칸은 뗀다', () {
    expect(ClipPathUtils.normalizedVideoExtension(null), '.mp4');
    expect(ClipPathUtils.normalizedVideoExtension(''), '.mp4');
    expect(ClipPathUtils.normalizedVideoExtension('  '), '.mp4');
    expect(ClipPathUtils.normalizedVideoExtension('mov'), '.mov');
    expect(ClipPathUtils.normalizedVideoExtension(' .webm '), '.webm');
  });

  // 받아 둘 원본 파일 이름(정리 잡 반복 872). 묶는 테스트가 없어서 제목의 `.trim()`을
  // 빼도 통과했다 - 그러면 빈칸뿐인 제목이 'clip_7' 대신 '_'가 되어, 어느 클립
  // 파일인지 이름으로 알 수 없게 된다('__d1.mp4').
  test('원본 파일 이름: 빈칸뿐인 제목은 clip_id, 쓸 수 없는 글자는 _', () async {
    expect(
        await ClipPathUtils.defaultSourcePathForClip(
            clipId: 7, title: '   ', remoteDocId: 'd1'),
        'media/local/clip_7_d1.mp4');
    expect(
        await ClipPathUtils.defaultSourcePathForClip(
            clipId: 7,
            title: '여행 vlog!',
            remoteDocId: 'd1',
            extensionHint: 'mov'),
        'media/local/여행_vlog__d1.mov');
  });
}
