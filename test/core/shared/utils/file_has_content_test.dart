// 파일이 있고 비어 있지 않은지(정리 잡 반복 302).
//
// 받다 끊겨 0바이트로 남은 영상·썸네일을 멀쩡한 것으로 보지 않게 하는
// 검사다. 전에는 다섯 파일 열네 자리가 손으로 적었다.
//
// 실행: flutter test test/core/shared/utils/file_has_content_test.dart
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/shared/utils/file_has_content.dart';

void main() {
  late Directory dir;

  setUp(() => dir = Directory.systemTemp.createTempSync('has_content'));
  tearDown(() => dir.deleteSync(recursive: true));

  test('없는 파일은 거짓', () async {
    expect(await fileHasContent(File('${dir.path}/none.mp4')), isFalse);
  });

  test('0바이트 파일은 거짓', () async {
    final f = File('${dir.path}/empty.mp4')..writeAsBytesSync(const []);
    expect(await fileHasContent(f), isFalse);
  });

  test('한 바이트라도 있으면 참', () async {
    final f = File('${dir.path}/one.mp4')..writeAsBytesSync(const [1]);
    expect(await fileHasContent(f), isTrue);
  });

  test('폴더 자리는 거짓', () async {
    expect(await fileHasContent(File(dir.path)), isFalse);
  });

  group('손으로 적은 자리가 없다', () {
    final pattern =
        RegExp(r'await (\w+)\.exists\(\) && await \1\.length\(\) > 0');
    const dataDir = 'lib/core/domain/collection_clip/data/datasources';

    test('옮긴 다섯 파일은 모두 이 함수를 쓴다', () {
      // 클립 데이터소스 셋은 반복 327에서 '저장해 둔 경로로 보기'를
      // ClipPathUtils.hasContentAt으로 옮겼다. 여기 수는 파일을 직접 든 자리만
      // 센다(절대 경로를 돌려주는 둘, 썸네일을 읽거나 받은 뒤 보는 둘).
      const uses = {
        '$dataDir/clip_file_sync_datasource.dart': 2,
        '$dataDir/clip_thumbnail_datasource.dart': 2,
        '$dataDir/clip_item_query_datasource.dart': 0,
        // 반복 303
        'lib/features/collection/clip/shorts/presentation/widgets/shorts_page.dart':
            2,
        'lib/features/content-studio/tts/data/data_sources/tts_remote_data_source.dart':
            1,
      };
      uses.forEach((path, count) {
        final code = File(path).readAsStringSync();
        expect(pattern.hasMatch(code), isFalse, reason: path);
        expect('fileHasContent('.allMatches(code).length, count, reason: path);
      });
    });

    // 반복 303에서 쇼츠 화면·TTS까지 옮겨 남은 자리가 없다.
    test('lib 어디에도 손으로 적은 자리가 없다', () {
      final left = <String, int>{};
      for (final file in Directory('lib')
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.dart'))
          // 함수 자신은 뺀다.
          .where((f) => !f.path.endsWith('utils/file_has_content.dart'))) {
        final n = pattern.allMatches(file.readAsStringSync()).length;
        if (n > 0) left[file.path] = n;
      }
      expect(left, isEmpty);
    });
  });
}
