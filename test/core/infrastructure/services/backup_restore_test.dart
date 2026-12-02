// 백업 되돌리기를 실제로 돌린다(정리 잡 반복 202, `backup_service` 커버리지 77 / 269줄).
//
// 되돌리기는 **지금 데이터를 백업 것으로 바꾸는** 길이다. 앞쪽 문턱(이상한 경로, 없는
// 파일, 해시 불일치, 고른 것이 없음)에서 막히면 **지금 데이터는 하나도 안 바뀌고** 임시
// 폴더도 남지 않아야 한다. 통과하면 DB·미디어가 제자리에 놓이고, 떠 둔 DB 사본을 지우고,
// 그때만 앱을 다시 켠다. 백업 zip은 앱의 압축 함수(`compressBackup`)로 진짜로 만든다.
// 파일 고르기와 앱 다시 켜기는 가짜.
//
// 실행: flutter test test/core/infrastructure/services/backup_restore_test.dart
import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/content/study_data_transfer.dart';
import 'package:parrokit/core/infrastructure/services/backup_cancelled.dart';
import 'package:parrokit/core/infrastructure/services/backup_service.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class _PathProvider extends PathProviderPlatform
    with MockPlatformInterfaceMixin {
  _PathProvider(this.docs);
  final String docs;
  @override
  Future<String?> getApplicationDocumentsPath() async => docs;
}

/// 파일 고르기 창. [path]가 null이면 그냥 닫은 것.
class _Picker extends FilePicker with MockPlatformInterfaceMixin {
  String? path;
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
    final picked = path;
    if (picked == null) return null;
    return FilePickerResult(
        [PlatformFile(name: p.basename(picked), size: 0, path: picked)]);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory root;
  late Directory app;
  late _Picker picker;
  late int restarts;
  final service = BackupService.instance;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('restore_test');
    app = Directory(p.join(root.path, 'app'))..createSync();
    PathProviderPlatform.instance = _PathProvider(app.path);
    picker = _Picker();
    FilePicker.platform = picker;
    restarts = 0;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('restart'), (_) async {
      restarts++;
      return 'ok'; // 플러그인은 글을 돌려받는다
    });
    // 지금 데이터.
    File(p.join(app.path, 'app.db')).writeAsStringSync('now-db');
    File(p.join(app.path, 'media', 'old.mp4'))
      ..createSync(recursive: true)
      ..writeAsStringSync('old');
  });

  tearDown(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('restart'), null);
    await root.delete(recursive: true);
  });

  /// 앱의 압축 함수로 백업 zip을 만든다(클립 갈래: DB + 미디어 하나).
  String makeBackup({List<String> parts = const ['clips']}) {
    final src = Directory(p.join(root.path, 'src'))..createSync();
    final db = File(p.join(src.path, 'app.db'))..writeAsStringSync('backup-db');
    final clip = File(p.join(src.path, 'media', 'clip.mp4'))
      ..createSync(recursive: true)
      ..writeAsStringSync('clip');
    final zipPath = p.join(root.path, 'backup.zip');
    BackupService.compressBackup(BackupCompressParams(
      zipPath: zipPath,
      dbPath: db.path,
      dbRelativePath: 'app.db',
      mediaPath: src.path,
      filePaths: [clip.path],
      mediaRelativeDir: '',
      timestamp: '2026-12-02T00:00:00.000',
      parts: parts,
    ));
    return zipPath;
  }

  /// zip 안 manifest를 고쳐 다시 쓴다.
  void editManifest(String zipPath, void Function(Map<String, dynamic>) edit) {
    final archive = ZipDecoder().decodeBytes(File(zipPath).readAsBytesSync());
    final out = Archive();
    for (final f in archive.files) {
      if (f.name == 'manifest.json') {
        final m = jsonDecode(utf8.decode(f.content as List<int>))
            as Map<String, dynamic>;
        edit(m);
        final bytes = utf8.encode(jsonEncode(m));
        out.addFile(ArchiveFile('manifest.json', bytes.length, bytes));
      } else {
        out.addFile(f);
      }
    }
    File(zipPath).writeAsBytesSync(ZipEncoder().encode(out));
  }

  String read(String rel) => File(p.join(app.path, rel)).readAsStringSync();
  List<String> leftovers() => [
        for (final e in app.listSync())
          if (p.basename(e.path).startsWith('.restore_tmp_') ||
              p.basename(e.path).contains('.bak_'))
            p.basename(e.path)
      ];

  test('본길: DB·미디어를 제자리에, 사본·임시 폴더를 치우고, 그때 앱을 다시 켠다', () async {
    picker.path = makeBackup();
    await service.restoreBackup();
    expect(read('app.db'), 'backup-db');
    expect(read('media/clip.mp4'), 'clip');
    expect(read('media/old.mp4'), 'old', reason: '백업에 없는 파일은 지우지 않는다');
    expect(File(p.join(app.path, 'manifest.json')).existsSync(), isTrue);
    expect(leftovers(), isEmpty);
    expect(restarts, 1);
  });

  test('고르기 창을 그냥 닫으면 취소(실패 아님), 아무것도 안 바뀐다', () async {
    picker.path = null;
    await expectLater(service.restoreBackup(), throwsA(isA<BackupCancelled>()));
    expect(read('app.db'), 'now-db');
    expect(restarts, 0);
  });

  test('해시가 다르면 막고 지금 데이터는 그대로, 임시 폴더도 안 남는다', () async {
    final zip = makeBackup();
    editManifest(zip, (m) => (m['entries'] as List).first['sha256'] = 'bad');
    picker.path = zip;
    await expectLater(
        service.restoreBackup(),
        throwsA(isA<StateError>()
            .having((e) => e.message, 'message', startsWith('Hash mismatch'))));
    expect(read('app.db'), 'now-db');
    expect(leftovers(), isEmpty);
    expect(restarts, 0);
  });

  test('manifest가 묶음 밖 경로를 가리키면 막는다', () async {
    final zip = makeBackup();
    editManifest(zip, (m) => (m['entries'] as List).add({'path': '../evil'}));
    picker.path = zip;
    await expectLater(
        service.restoreBackup(),
        throwsA(isA<StateError>()
            .having((e) => e.message, 'message', startsWith('Unsafe path'))));
    expect(read('app.db'), 'now-db');
    expect(leftovers(), isEmpty);
  });

  test('manifest에 적힌 파일이 zip에 없으면 막는다', () async {
    final zip = makeBackup();
    editManifest(
        zip, (m) => (m['entries'] as List).add({'path': 'media/ghost.mp4'}));
    picker.path = zip;
    await expectLater(
        service.restoreBackup(),
        throwsA(isA<StateError>()
            .having((e) => e.message, 'message', startsWith('Missing file'))));
    expect(read('app.db'), 'now-db');
    expect(restarts, 0);
  });

  test('고른 갈래가 이 백업에 없으면 다 불러온 척하지 않고 막는다', () async {
    picker.path = makeBackup();
    await expectLater(
        service.restoreBackup(
            only:
                const BackupParts(clips: false, sentences: true, words: false)),
        throwsA(isA<Exception>().having((e) => e.toString(), 'message',
            contains(backupNothingRestoredMessage))));
    expect(read('app.db'), 'now-db');
    expect(leftovers(), isEmpty);
    expect(restarts, 0);
  });

  test('지난 되돌리기의 숫자를 지운다', () async {
    service.lastStudyRestore = (sentences: 3, words: 2);
    picker.path = null;
    await expectLater(service.restoreBackup(), throwsA(isA<BackupCancelled>()));
    expect(service.lastStudyRestore, (sentences: 0, words: 0));
  });
}
