// 클립 메타의 칸 이름: 쓰는 쪽과 받는 쪽이 맞는가(정리 잡 반복 174).
//
// 클립을 서버나 구글 드라이브로 옮기면 메타(제목·길이·구간·태그·폴더 이름·파일
// 경로)를 적는다. **다른 기기**가 그 메타를 받아 클립을 만든다
// (`clip_remote_library_sync_datasource`). 칸 이름은 양쪽이 손으로 적는다.
//
// - 드라이브 쪽은 `drive_pull_folder_test`가 실제로 적고 받아 본다
// - **서버 쪽은 왕복을 보는 테스트가 없었다.** 서버로 옮기는 쪽이
//   `docRef.set({...})`에 이름을 하나 틀리면 다른 기기에서 그 칸만 조용히
//   빈다(썸네일 없음, 제목 '제목 없음', 구간 없음)
//
// 쓰는 쪽은 큰 함수 안의 맵이라 꺼내기 어렵다 - 소스에서 그 맵을 잘라 읽는다.
//
// 실행: flutter test test/core/domain/collection_clip/clip_meta_field_parity_test.dart
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _reader =
    'lib/core/domain/collection_clip/data/datasources/clip_remote_library_sync_datasource.dart';
const _serverWriter =
    'lib/core/domain/collection_clip/data/repositories/clip_migration_repository_impl.dart';
const _driveWriter =
    'lib/core/domain/collection_clip/data/datasources/clip_cloud_metadata_datasource.dart';

String _code(String path) => File(path)
    .readAsLinesSync()
    .where((line) => !line.trimLeft().startsWith('//'))
    .join('\n');

/// [source]에서 [marker] 뒤 첫 `{`부터 짝이 맞는 `}`까지. 작은따옴표 글 안의
/// 괄호(`'${…}'`)는 세지 않는다.
String _mapAfter(String source, String marker) {
  final at = source.indexOf(marker);
  if (at < 0) throw StateError('$marker를 못 찾았다');
  final open = source.indexOf('{', at);
  var depth = 0;
  var inString = false;
  for (var i = open; i < source.length; i++) {
    final c = source[i];
    if (c == "'" && source[i - 1] != r'\') inString = !inString;
    if (inString) continue;
    if (c == '{') depth++;
    if (c == '}') {
      depth--;
      if (depth == 0) return source.substring(open, i + 1);
    }
  }
  throw StateError('$marker 뒤 맵이 닫히지 않는다');
}

/// 맵 글자에 적힌 칸 이름(`'name':`). 상수 칸(`ClipStorageConstants.…:`)은 뺀다.
Set<String> _writtenKeys(String block) =>
    {for (final m in RegExp(r"'([A-Za-z]+)':").allMatches(block)) m.group(1)!};

/// 받는 쪽이 읽는 칸 이름(`data['name']`·`doc.data()['name']`).
Set<String> _readKeys(String source) => {
      for (final m
          in RegExp(r"(?:data|\(\))\['([A-Za-z]+)'\]").allMatches(source))
        m.group(1)!
    };

/// 구간 하나의 칸(`raw['startMs']` …).
Set<String> _segmentReadKeys(String source) =>
    {for (final m in RegExp(r"raw\['([A-Za-z]+)'\]").allMatches(source)) m.group(1)!};

void main() {
  final reader = _code(_reader);
  final serverBlock = _mapAfter(_code(_serverWriter), 'await docRef.set(');
  final driveBlock = _mapAfter(_code(_driveWriter), 'return {');

  test('서버로 옮길 때 받는 쪽이 읽는 칸을 모두 적는다', () {
    expect(_readKeys(reader).difference(_writtenKeys(serverBlock)), isEmpty);
  });

  test('드라이브로 옮길 때도 받는 쪽이 읽는 칸을 모두 적는다', () {
    // 드라이브는 내려받기 주소가 없다 - 파일을 경로로 찾는다(받는 쪽도 드라이브
    // 갈래에서는 이 둘을 안 읽는다).
    const serverOnly = {'downloadUrl', 'thumbnailDownloadUrl'};
    expect(
        _readKeys(reader)
            .difference(serverOnly)
            .difference(_writtenKeys(driveBlock)),
        isEmpty);
  });

  test('구간 하나의 칸도 양쪽이 적는다', () {
    final segmentKeys = _segmentReadKeys(reader);
    expect(segmentKeys, {'startMs', 'endMs', 'original', 'pron', 'trans'});
    expect(segmentKeys.difference(_writtenKeys(serverBlock)), isEmpty);
    expect(segmentKeys.difference(_writtenKeys(driveBlock)), isEmpty);
  });

  // 이 검사의 꼴이 살아 있는지(반복 154·155의 교훈).
  test('위 검사가 칸 이름을 실제로 읽는다', () {
    // 받는 쪽: 서버 갈래·드라이브 갈래·클립 줄 만들기가 모두 잡힌다.
    expect(_readKeys(reader),
        containsAll(['remoteDocId', 'storagePath', 'title', 'segments']));
    // 쓰는 쪽 맵을 끝까지 잘랐다(맨 뒤쪽 칸까지 들었다).
    expect(_writtenKeys(serverBlock), containsAll(['title', 'tags', 'updatedAt']));
    expect(_writtenKeys(driveBlock),
        containsAll(['schemaVersion', 'tags', 'updatedAt']));
    // 서버 맵이 그다음 맵(드라이브 파일 속성)까지 넘어가지 않았다.
    expect(_writtenKeys(serverBlock), isNot(contains('metadataPath')));
    // 글 안 괄호를 세지 않는다.
    expect(_mapAfter("x({'a': '\${b}', 'c': 1}) {'d': 2}", 'x('),
        "{'a': '\${b}', 'c': 1}");
  });
}
