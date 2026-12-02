// 백업 되돌리기: 문장·단어·진도 갈래(정리 잡 반복 254).
//
// `backup_restore_test.dart`는 클립 갈래(DB·미디어)만 돌렸다. 문장·단어를 고르면 앱 파일은
// **건드리지 않고** 문장·단어 글과 진도만 읽어 들이는 길이 있는데 한 번도 돌지 않았다.
// 틀리면 문장만 골랐는데 DB가 바뀌거나 앱이 다시 켜지고, 고르지 않은 단어 진도가 섞인다.
//
// - 문장만 고르면: 문장과 문장 진도만 들어오고, 단어·단어 진도·DB는 그대로, 앱도 안 켠다
// - 문장 글이 망가져도 진도는 이어서 되돌린다(넘어지지 않는다)
// - 클립과 함께 고르면 DB도 바꾸지만, 문장 글·진도 파일은 앱 폴더에 남기지 않는다
//
// 실행: flutter test test/core/infrastructure/services/backup_restore_study_test.dart
import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/content/my_sentence_store.dart';
import 'package:parrokit/core/content/my_word_store.dart';
import 'package:parrokit/core/content/practice_calendar.dart';
import 'package:parrokit/core/content/progress_transfer.dart';
import 'package:parrokit/core/content/speaking_xp.dart';
import 'package:parrokit/core/content/study_data_transfer.dart';
import 'package:parrokit/core/infrastructure/services/backup_service.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _PathProvider extends PathProviderPlatform
    with MockPlatformInterfaceMixin {
  _PathProvider(this.docs);
  final String docs;
  @override
  Future<String?> getApplicationDocumentsPath() async => docs;
}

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
  const account = 'guest';
  final xpKey = speakingXpKey(account);
  final wordKey = PracticeCalendar.wordHistoryKey(account);

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    root = await Directory.systemTemp.createTemp('restore_study_test');
    app = Directory(p.join(root.path, 'app'))..createSync();
    PathProviderPlatform.instance = _PathProvider(app.path);
    picker = _Picker();
    FilePicker.platform = picker;
    restarts = 0;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('restart'), (_) async {
      restarts++;
      return 'ok';
    });
    File(p.join(app.path, 'app.db')).writeAsStringSync('now-db');
  });

  tearDown(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('restart'), null);
    await root.delete(recursive: true);
  });

  /// 문장 하나·단어 하나·문장 진도·단어 진도를 담은 백업을 앱의 압축 함수로 만든다.
  Future<String> makeBackup({String? studyJson}) async {
    final src = Directory(p.join(root.path, 'src'))..createSync();
    final db = File(p.join(src.path, 'app.db'))..writeAsStringSync('backup-db');
    SharedPreferences.setMockInitialValues({xpKey: 42, wordKey: '[1]'});
    final progress = await exportProgress();
    SharedPreferences.setMockInitialValues({});
    final zipPath = p.join(root.path, 'backup.zip');
    BackupService.compressBackup(BackupCompressParams(
      zipPath: zipPath,
      dbPath: db.path,
      dbRelativePath: 'app.db',
      mediaPath: src.path,
      filePaths: const [],
      mediaRelativeDir: '',
      timestamp: '2026-12-03T00:00:00.000',
      studyJson: studyJson ??
          jsonEncode({
            'version': studyDataVersion,
            'sentences': [
              {'language': '영어', 'text': 'Hello there'},
            ],
            'words': [
              {'language': '영어', 'word': 'apple', 'meaning': '사과'},
            ],
          }),
      progressJson: progress,
      parts: const ['clips', 'sentences', 'words'],
    ));
    return zipPath;
  }

  String read(String rel) => File(p.join(app.path, rel)).readAsStringSync();
  List<String> leftovers() => [
        for (final e in app.listSync())
          if (p.basename(e.path).startsWith('.restore_tmp_') ||
              p.basename(e.path).contains('.bak_'))
            p.basename(e.path)
      ];

  test('문장만 고르면 문장과 문장 진도만, DB·단어는 그대로, 앱도 안 켠다', () async {
    picker.path = await makeBackup();
    await service.restoreBackup(
        only: const BackupParts(clips: false, sentences: true, words: false));

    final sentences = await MySentenceStore.load(account);
    expect(sentences.map((s) => s.text), ['Hello there']);
    expect(await MyWordStore.load(account), isEmpty);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getInt(xpKey), 42);
    expect(prefs.containsKey(wordKey), isFalse);
    expect(service.lastStudyRestore, (sentences: 1, words: 0));

    expect(read('app.db'), 'now-db');
    expect(restarts, 0);
    expect(leftovers(), isEmpty);
  });

  test('단어만 고르면 단어와 단어 진도만', () async {
    picker.path = await makeBackup();
    await service.restoreBackup(
        only: const BackupParts(clips: false, sentences: false, words: true));

    expect(await MySentenceStore.load(account), isEmpty);
    expect((await MyWordStore.load(account)).map((w) => w.word), ['apple']);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.containsKey(xpKey), isFalse);
    expect(prefs.getString(wordKey), '[1]');
    expect(read('app.db'), 'now-db');
    expect(restarts, 0);
  });

  test('문장 글이 망가져도 넘어지지 않고 진도는 되돌린다', () async {
    picker.path = await makeBackup(studyJson: '{not json');
    await service.restoreBackup(
        only: const BackupParts(clips: false, sentences: true, words: true));
    expect(await MySentenceStore.load(account), isEmpty);
    expect(service.lastStudyRestore, (sentences: 0, words: 0));
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getInt(xpKey), 42);
  });

  test('클립과 함께 고르면 DB도 바꾸지만 문장 글·진도 파일은 앱 폴더에 안 남긴다', () async {
    picker.path = await makeBackup();
    await service.restoreBackup();
    expect(read('app.db'), 'backup-db');
    expect(File(p.join(app.path, studyDataFileName)).existsSync(), isFalse);
    expect(File(p.join(app.path, progressDataFileName)).existsSync(), isFalse);
    expect((await MySentenceStore.load(account)), hasLength(1));
    expect(restarts, 1);
  });
}
