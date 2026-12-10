// 쇼츠 피드의 썸네일(정리 잡 반복 510).
//
// 무엇이 나오는지는 `shorts_repository_test`가 본다. 남은 것은 썸네일(111–118):
// 저장해 둔 썸네일 파일이 있으면 그것을 읽는다(상대 길이면 문서 폴더 아래).
// 없을 때만 영상에서 새로 뽑고, 뽑다 터지면 썸네일 없이 간다. 저장해 둔 것이
// 있는데 또 뽑으면 쇼츠를 넘길 때마다 영상을 열어 느려진다.
//
// 실행: flutter test test/features/collection/shorts_repository_thumbnail_test.dart
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/data/local/app_database.dart';
import 'package:parrokit/features/collection/clip/shorts/data/shorts_repository.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

const _thumbChannel = MethodChannel('plugins.justsoft.xyz/video_thumbnail');

class _PathProvider extends PathProviderPlatform
    with MockPlatformInterfaceMixin {
  _PathProvider(this.docs);
  final String docs;

  @override
  Future<String?> getApplicationDocumentsPath() async => docs;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory docs;
  late AppDatabase db;
  late ShortsRepository repo;
  late List<String> extracted;
  late Object? extractAnswer;

  setUp(() {
    docs = Directory.systemTemp.createTempSync('shorts_thumb');
    PathProviderPlatform.instance = _PathProvider(docs.path);
    db = AppDatabase.withExecutor(NativeDatabase.memory());
    repo = ShortsRepository(db, currentUid: () => null);
    extracted = [];
    extractAnswer = Uint8List.fromList([9, 9]);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_thumbChannel, (call) async {
      extracted.add((call.arguments as Map)['video'] as String);
      final answer = extractAnswer;
      if (answer is Exception) throw answer;
      return answer;
    });
  });

  tearDown(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_thumbChannel, null);
    await db.close();
    docs.deleteSync(recursive: true);
  });

  Future<void> clip({String? thumbnail, String video = ''}) =>
      db.into(db.clips).insert(ClipsCompanion.insert(
            title: 'c',
            filePath: video,
            durationMs: 1,
            thumbnailFilePath: Value(thumbnail),
          ));

  Future<Uint8List?> thumb() async =>
      (await repo.getRandomClips(limit: 5)).single.thumbnail;

  test('저장해 둔 썸네일이 상대 길이면 문서 폴더 아래에서 읽고, 영상에서 뽑지 않는다', () async {
    Directory('${docs.path}/thumbs').createSync();
    File('${docs.path}/thumbs/a.jpg').writeAsBytesSync([1, 2, 3]);
    await clip(thumbnail: 'thumbs/a.jpg', video: 'media/a.mp4');
    expect(await thumb(), [1, 2, 3]);
    expect(extracted, isEmpty);
  });

  test('저장해 둔 썸네일이 맨 길이면 그 파일을 읽는다', () async {
    final file = File('${docs.path}/abs.jpg')..writeAsBytesSync([4, 5]);
    await clip(thumbnail: file.path, video: 'media/a.mp4');
    expect(await thumb(), [4, 5]);
  });

  test('저장해 둔 썸네일 파일이 없으면 영상(문서 폴더 아래)에서 뽑는다', () async {
    await clip(thumbnail: 'thumbs/gone.jpg', video: 'media/a.mp4');
    expect(await thumb(), [9, 9]);
    expect(extracted, ['${docs.path}/media/a.mp4']);
  });

  test('영상에서 뽑다 터지면 썸네일 없이 간다', () async {
    extractAnswer = PlatformException(code: 'DECODE');
    await clip(video: '/v/a.mp4');
    expect(await thumb(), isNull);
    expect(extracted, ['/v/a.mp4']);
  });

  test('틀 영상도 썸네일도 없으면 뽑으러 가지 않는다', () async {
    await clip(thumbnail: '');
    expect(await thumb(), isNull);
    expect(extracted, isEmpty);
  });
}
