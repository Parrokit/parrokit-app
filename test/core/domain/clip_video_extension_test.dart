// 옮길 영상의 원격 확장자 규칙(정리 잡 반복 901).
//
// "경로의 확장자, 없으면 .mp4"가 드라이브 파일 이름과 옮기기 두 길(서버·드라이브)에
// 따로 적혀 있었고, 옮기기 쪽 둘은 확장자 없는 파일을 아무도 안 봐서 뒤집어도
// 통과했다. `ClipPathUtils.videoExtensionOf` 하나로 모았다 - 셋 중 하나만 바뀌면
// 확장자 없는 영상의 원격 이름이 길마다 달라진다.
//
// 실행: flutter test test/core/domain/clip_video_extension_test.dart
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/domain/collection_clip/data/utils/clip_path_utils.dart';

void main() {
  test('확장자가 있으면 그대로, 없으면 .mp4', () {
    expect(ClipPathUtils.videoExtensionOf('/docs/media/a.mov'), '.mov');
    expect(ClipPathUtils.videoExtensionOf('/docs/media/a'), '.mp4');
  });

  test('드라이브 파일 이름도 같은 규칙', () {
    expect(
        ClipPathUtils.buildDriveFileName('/docs/media/a.webm'), 'video.webm');
    expect(ClipPathUtils.buildDriveFileName('/docs/media/a'), 'video.mp4');
  });

  test('lib/에서 이 규칙은 한 곳에만 있다', () {
    final copies = <String>[];
    for (final f in Directory('lib').listSync(recursive: true)) {
      if (f is! File || !f.path.endsWith('.dart')) continue;
      if (RegExp(r"isEmpty\s*\?\s*'\.mp4'").hasMatch(f.readAsStringSync())) {
        copies.add(f.path);
      }
    }
    expect(copies,
        ['lib/core/domain/collection_clip/data/utils/clip_path_utils.dart']);
    final migration = File('lib/core/domain/collection_clip/data/repositories/'
            'clip_migration_repository_impl.dart')
        .readAsStringSync();
    expect('ClipPathUtils.videoExtensionOf(absPath)'.allMatches(migration),
        hasLength(2));
  });
}
