// 클립 저장 위치·주인 값을 상수에서만 꺼낸다(정리 잡 반복 173).
//
// `ClipStorageConstants` 머리말은 "반드시 이 상수를 통해서만"이라고 적었는데
// 세 자리가 글자를 손으로 적고 있었다.
//
// - 영상 없음 안내(`missing_video_text`): `== 'server'`로 **안내 말을 가른다**.
//   서버 값 이름이 바뀌면 서버에만 둔 클립에도 '지웠거나 옮긴 것 같아요'가 뜬다
// - 플레이어 화면: 값이 없을 때 `?? 'local'`
// - 구글 드라이브 올리기: 파일 속성에 `'gdrive'` 둘
//
// 실행: flutter test test/core/domain/collection_clip/clip_storage_value_test.dart
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/domain/collection_clip/data/constants/clip_storage_constants.dart';
import 'package:parrokit/features/collection/clip/missing_video_text.dart';

const _constantsFile =
    'lib/core/domain/collection_clip/data/constants/clip_storage_constants.dart';

/// 그 자리에 올 수 있는 저장 위치·주인 값 글자.
final _valueLiteral =
    RegExp(r"'(gdrive|server|local|device|app_account|cloud_account)'");

String _code(String path) => File(path)
    .readAsLinesSync()
    .where((line) => !line.trimLeft().startsWith('//'))
    .join('\n');

/// 일부러 빼는 곳.
/// - 생성 파일(`*.g.dart`): 표 정의에서 만들어진다
/// - 표 정의(`tables/`): drift 기본값 - 아래 '표 기본값' 테스트가 상수와 맞춘다
/// - 옛 마이그레이션(`migrations/`): **그때의 SQL**이다. 고치면 옛 DB를 올릴 때
///   다른 일을 한다
bool _skipped(String path) =>
    path == _constantsFile ||
    path.endsWith('.g.dart') ||
    path.startsWith('lib/data/local/tables/') ||
    path.startsWith('lib/data/local/migrations/');

List<String> _dartFiles() => [
      for (final entity in Directory('lib').listSync(recursive: true))
        if (entity is File && entity.path.endsWith('.dart')) entity.path,
    ];

void main() {
  test('상수 파일 밖에서 저장 위치·주인 값을 손으로 적지 않는다', () {
    final offenders = <String>[];
    for (final path in _dartFiles()) {
      if (_skipped(path)) continue;
      for (final m in _valueLiteral.allMatches(_code(path))) {
        offenders.add('$path: ${m.group(0)}');
      }
    }
    expect(offenders, isEmpty);
  });

  test('표 기본값이 상수와 같다', () {
    // 기본값이 상수와 어긋나면 새로 만든 클립이 어느 갈래에도 안 든다.
    for (final table in ['clips', 'collections', 'groups']) {
      final source = _code('lib/data/local/tables/$table.dart');
      expect(
          source,
          contains(
              "withDefault(const Constant('${ClipStorageConstants.storageModeLocal}'))"),
          reason: table);
    }
    expect(_code('lib/data/local/tables/clips.dart'),
        contains("Constant('${ClipStorageConstants.ownerScopeDevice}')"));
  });

  test('영상 없음 안내가 상수로 서버 클립을 가린다', () {
    expect(missingVideoHint(ClipStorageConstants.storageModeServer),
        videoNotOnDeviceHint);
    expect(missingVideoHint(ClipStorageConstants.storageModeLocal),
        videoMissingHint);
    expect(missingVideoHint(ClipStorageConstants.storageModeGoogleDrive),
        videoMissingHint);
  });

  // 이 검사의 꼴이 살아 있는지(반복 154·155의 교훈).
  test('위 검사가 손으로 적은 값을 실제로 찾는다', () {
    expect(_valueLiteral.hasMatch("storageMode == 'server'"), isTrue);
    expect(_valueLiteral.hasMatch("'storageMode': 'gdrive',"), isTrue);
    expect(_valueLiteral.hasMatch('ClipStorageConstants.storageModeServer'),
        isFalse);
    // 상수 파일 안에는 있다 - 그러니 훑는 꼴이 맞다.
    expect(_valueLiteral.hasMatch(_code(_constantsFile)), isTrue);
    expect(_dartFiles(), contains(_constantsFile));
    expect(
        _dartFiles(),
        contains('lib/core/infrastructure/services/cloud/'
            'google_drive_storage_service.dart'));
  });
}
