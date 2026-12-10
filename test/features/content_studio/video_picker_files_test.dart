// 파일에서 영상 고르기(정리 잡 반복 902).
//
// 이 고르개를 부르는 테스트가 없어서 `result.files.isEmpty`를 뒤집어도 통과했다 -
// 그러면 아무것도 안 고르고 닫았을 때(빈 목록) `files.first`에서 던지고, 고른
// 파일은 null로 버린다. 가짜 `FilePicker`로 세 갈래를 본다.
//
// 실행: flutter test test/features/content_studio/video_picker_files_test.dart
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/features/content-studio/captioning/data/adapters/video_picker_files.dart';
import 'package:parrokit/features/content-studio/captioning/data/ports/video_picker_port.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class _Picker extends FilePicker with MockPlatformInterfaceMixin {
  FilePickerResult? result;
  List<String>? lastExtensions;

  @override
  Future<FilePickerResult?> pickFiles({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileLoading,
    bool allowCompression = false,
    int compressionQuality = 0,
    bool allowMultiple = false,
    bool withData = false,
    bool withReadStream = false,
    bool lockParentWindow = false,
    bool readSequential = false,
  }) async {
    lastExtensions = allowedExtensions;
    return result;
  }
}

void main() {
  late _Picker picker;
  late Directory dir;

  setUp(() {
    picker = _Picker();
    FilePicker.platform = picker;
    dir = Directory.systemTemp.createTempSync('picker');
  });
  tearDown(() => dir.deleteSync(recursive: true));

  test('닫거나 빈 목록이면 null', () async {
    picker.result = null;
    expect(await VideoPickerFiles().pick(PickSource.files), isNull);
    picker.result = FilePickerResult(const []);
    expect(await VideoPickerFiles().pick(PickSource.files), isNull);
  });

  test('고른 파일은 경로와 실제 크기로 돌려준다', () async {
    final file = File('${dir.path}/a.mov')..writeAsStringSync('12345');
    picker.result = FilePickerResult(
        [PlatformFile(name: 'a.mov', size: 0, path: file.path)]);
    final picked = await VideoPickerFiles().pick(PickSource.files);
    expect(picked?.path, file.path);
    expect(picked?.platformFile.size, 5);
    expect(picker.lastExtensions, containsAll(['mp4', 'mov', 'mp3']));
  });

  test('경로가 없는 파일이나 갤러리 요청은 null', () async {
    picker.result = FilePickerResult([PlatformFile(name: 'x.mp4', size: 1)]);
    expect(await VideoPickerFiles().pick(PickSource.files), isNull);
    expect(await VideoPickerFiles().pick(PickSource.gallery), isNull);
  });
}
