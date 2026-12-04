// 클립 고치기 저장이 받은 것을 그대로 넘기고 화면을 깨우는지(정리 잡 반복 526).
//
// 저장 자체(`updateMedia`: 경로 지키기·구간 바꾸기·태그)는
// `clip_repository_media_test`·`clip_edit_keeps_path_test`가 본다. 자막 만들기
// 화면이 부르는 것은 `ClipProvider.updateClip`(9줄 모두 안 돎)이다. 하나라도
// 안 넘기면 고친 것이 조용히 안 저장된다(예: 저장 방식). 저장 뒤 한 번 알려야
// 보관함이 새 제목을 그린다.
//
// 실행: flutter test test/core/state/clip_update_clip_test.dart
import 'dart:io';

import 'package:drift/drift.dart' show Value, innerJoin;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/state/provider/clip_provider.dart';
import 'package:parrokit/data/local/app_database.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class _Paths extends PathProviderPlatform with MockPlatformInterfaceMixin {
  _Paths(this.docs);
  final String docs;
  @override
  Future<String?> getApplicationDocumentsPath() async => docs;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory root;
  late AppDatabase db;
  late ClipProvider clips;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('update_clip');
    final docs = '${root.path}/Documents';
    PathProviderPlatform.instance = _Paths(docs);
    Directory('$docs/videos').createSync(recursive: true);
    Directory('$docs/media/thumbnails').createSync(recursive: true);
    File('$docs/videos/a.mp4').writeAsBytesSync(List.filled(10, 1));
    File('$docs/media/thumbnails/clip.jpg').writeAsBytesSync([1]);
    db = AppDatabase.withExecutor(NativeDatabase.memory());
    // 저장 뒤 용량을 다시 셀 때 로그인 계정을 묻는다. Firebase 없이 "로그아웃"으로 둔다.
    clips = ClipProvider(db, currentUid: () => null);
  });

  tearDown(() async {
    await pumpEventQueue();
    clips.dispose();
    await db.close();
    await root.delete(recursive: true);
  });

  Future<int> insertClip() => db.into(db.clips).insert(ClipsCompanion.insert(
        title: '처음 제목',
        filePath: 'videos/a.mp4',
        sourceFilePath: const Value('videos/a.mp4'),
        thumbnailFilePath: const Value('media/thumbnails/clip.jpg'),
        storageBytes: const Value(10),
        durationMs: 1000,
      ));

  Segment seg(int clipId, int start, String text) => Segment(
      id: 0,
      clipId: clipId,
      startMs: start,
      endMs: start + 500,
      original: text,
      pron: '',
      trans: '');

  test('받은 것을 모두 저장에 넘기고, 끝난 뒤 한 번 알린다', () async {
    final id = await insertClip();
    var heard = 0;
    clips.addListener(() => heard++);

    await clips.updateClip(
      clipId: id,
      collectionName: '여행',
      clipTitle: '새 제목',
      filePath: 'videos/a.mp4',
      durationMs: 2500,
      segments: [seg(id, 1000, '둘'), seg(id, 0, '하나')],
      tags: ['여름', '바다'],
      storageMode: 'server',
    );

    final row =
        await (db.select(db.clips)..where((c) => c.id.equals(id))).getSingle();
    expect(row.title, '새 제목');
    expect(row.durationMs, 2500);
    expect(row.storageMode, 'server');
    final collection = await (db.select(db.collections)
          ..where((c) => c.id.equals(row.collectionId!)))
        .getSingle();
    expect(collection.name, '여행');

    final segments =
        await (db.select(db.segments)..where((s) => s.clipId.equals(id))).get();
    expect(segments.map((s) => s.original).toSet(), {'하나', '둘'});

    final tagNames = await (db.select(db.clipTags).join([
      innerJoin(db.tags, db.tags.id.equalsExp(db.clipTags.tagId)),
    ])
          ..where(db.clipTags.clipId.equals(id)))
        .map((r) => r.readTable(db.tags).name)
        .get();
    expect(tagNames.toSet(), {'여름', '바다'});

    expect(heard, greaterThan(0), reason: '보관함이 새 제목을 그리게');
  });

  test('저장 방식을 안 주면 그대로 둔다', () async {
    final id = await insertClip();
    await clips.updateClip(
      clipId: id,
      collectionName: null,
      clipTitle: '제목만',
      filePath: 'videos/a.mp4',
      durationMs: 1000,
      segments: const [],
      tags: null,
    );
    final row =
        await (db.select(db.clips)..where((c) => c.id.equals(id))).getSingle();
    expect(row.title, '제목만');
    expect(row.storageMode, 'local');
    expect(row.collectionId, isNull);
  });
}
