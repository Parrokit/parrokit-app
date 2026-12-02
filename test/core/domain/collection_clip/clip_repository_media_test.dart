// 클립 만들기·고치기와 보이는 클립 고르기(정리 잡 반복 215, `clip_repository_impl` 60 / 156줄).
//
// - 새 클립은 **이 기기 것**으로, 고른 콜렉션은 **기기 범위**에 만든다
// - 고치기에서 **영상을 안 바꿨으면 파일 경로·원본·크기를 건드리지 않는다** - 서버·드라이브
//   클립은 경로가 빈 값이라 덮으면 크기가 0이 된다(주석)
// - 구간은 통째로 바꾸고, 태그는 준 때만 바꾼다(겹친 이름은 하나로)
// - 클립이 빠져나간 콜렉션이 비면 치운다(원격도)
//
// 실행: flutter test test/core/domain/collection_clip/clip_repository_media_test.dart
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/domain/collection_clip/data/datasources/clip_file_sync_datasource.dart';
import 'package:parrokit/core/domain/collection_clip/data/datasources/clip_firestore_metadata_datasource.dart';
import 'package:parrokit/core/domain/collection_clip/data/datasources/clip_item_query_datasource.dart';
import 'package:parrokit/core/domain/collection_clip/data/datasources/clip_source_ref_datasource.dart';
import 'package:parrokit/core/domain/collection_clip/data/datasources/clip_thumbnail_datasource.dart';
import 'package:parrokit/core/domain/collection_clip/data/datasources/library_entity_sync_coordinator.dart';
import 'package:parrokit/core/domain/collection_clip/data/repositories/clip_repository_impl.dart';
import 'package:parrokit/core/infrastructure/services/cloud/google_drive_storage_service.dart';
import 'package:parrokit/data/local/app_database.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class _PathProvider extends PathProviderPlatform
    with MockPlatformInterfaceMixin {
  _PathProvider(this.docs);
  final String docs;
  @override
  Future<String?> getApplicationDocumentsPath() async => docs;
}

class _Drive extends GoogleDriveStorageService {
  @override
  Future<String?> currentAccountKey() async => null;
}

class _Thumbs implements ClipThumbnailDatasource {
  final calls = <String>[];
  @override
  Future<String?> ensureThumbnailFile(
      {required int clipId,
      required String videoPath,
      String? existingThumbnailPath,
      String? remoteDocId}) async {
    calls.add(videoPath);
    return existingThumbnailPath ?? 'media/thumbnails/clip_$clipId.jpg';
  }

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _Coordinator implements LibraryEntitySyncCoordinator {
  final deleted = <int>[];
  @override
  Future<void> deleteCollection(int id) async => deleted.add(id);
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _Unused
    implements
        ClipFileSyncDatasource,
        ClipItemQueryDatasource,
        ClipFirestoreMetadataDatasource {
  @override
  dynamic noSuchMethod(Invocation i) =>
      throw UnsupportedError('${i.memberName}은 이 길에서 부르면 안 된다');
}

Segment _seg(int start, String text) => Segment(
    id: 0,
    clipId: 0,
    startMs: start,
    endMs: start + 1,
    original: text,
    pron: '',
    trans: '');

void main() {
  late Directory docs;
  late AppDatabase db;
  late _Thumbs thumbs;
  late _Coordinator coordinator;
  late ClipRepositoryImpl repo;
  late String video;

  setUp(() async {
    docs = await Directory.systemTemp.createTemp('clip_repo');
    PathProviderPlatform.instance = _PathProvider(docs.path);
    video = '${docs.path}/v.mp4';
    await File(video).writeAsBytes(List.filled(6, 0));
    db = AppDatabase.withExecutor(NativeDatabase.memory());
    thumbs = _Thumbs();
    coordinator = _Coordinator();
    final unused = _Unused();
    repo = ClipRepositoryImpl(
      db: db,
      sourceRefDatasource:
          ClipSourceRefDatasource(db, _Drive(), currentUid: () => 'u1'),
      thumbnailDatasource: thumbs,
      fileSyncDatasource: unused,
      itemQueryDatasource: unused,
      firestoreMetadataDatasource: unused,
      libraryEntitySyncCoordinator: coordinator,
    );
  });

  tearDown(() async {
    await db.close();
    await docs.delete(recursive: true);
  });

  Future<Clip> only() async => (await db.select(db.clips).get()).single;
  Future<List<String>> segmentTexts(int id) async => [
        for (final s in await (db.select(db.segments)
              ..where((s) => s.clipId.equals(id)))
            .get())
          s.original
      ];
  Future<Set<String>> tagNames(int id) async {
    final names = <String>{};
    for (final ct in await (db.select(db.clipTags)
          ..where((c) => c.clipId.equals(id)))
        .get()) {
      names.add((await (db.select(db.tags)..where((t) => t.id.equals(ct.tagId)))
              .getSingle())
          .name);
    }
    return names;
  }

  group('만들기', () {
    test('기기 것으로, 콜렉션은 이름을 다듬어 기기 범위에, 크기·썸네일·구간·태그', () async {
      await repo.addMedia(
        collectionName: '  여행 ',
        clipTitle: '첫 클립',
        filePath: video,
        durationMs: 1000,
        segments: [_seg(0, 'a'), _seg(10, 'b')],
        tags: ['노래', '노래', '일본어'],
      );
      final clip = await only();
      expect(clip.ownerScope, 'device');
      expect(clip.storageMode, 'local');
      expect(clip.sourceFilePath, video);
      expect(clip.storageBytes, 6);
      expect(clip.thumbnailFilePath, 'media/thumbnails/clip_${clip.id}.jpg');
      final col = await db.collectionsDao.findById(clip.collectionId!);
      expect([col!.name, col.storageMode], ['여행', 'local']);
      expect(await segmentTexts(clip.id), ['a', 'b']);
      expect(await tagNames(clip.id), {'노래', '일본어'});
    });

    test('콜렉션 이름이 비면 미분류, 같은 이름 태그는 하나만 만든다', () async {
      await db.into(db.tags).insert(TagsCompanion.insert(name: '노래'));
      await repo.addMedia(
          collectionName: '  ',
          clipTitle: 't',
          filePath: video,
          durationMs: 1,
          segments: const [],
          tags: ['노래']);
      expect((await only()).collectionId, isNull);
      expect(await db.select(db.tags).get(), hasLength(1));
    });
  });

  group('고치기', () {
    Future<int> serverClip() async {
      final col = await db.collectionsDao.findOrCreate('옛', 'server');
      final id = await db.into(db.clips).insert(ClipsCompanion.insert(
            title: '옛 제목',
            filePath: '',
            durationMs: 1,
            collectionId: Value(col.id),
            storageMode: const Value('server'),
            ownerScope: const Value('app_account'),
            ownerKey: const Value('u1'),
            storageBytes: const Value(999),
          ));
      await db.into(db.segments).insert(SegmentsCompanion.insert(
          clipId: id,
          startMs: 0,
          endMs: 1,
          original: '옛 구간',
          pron: '',
          trans: ''));
      final tag =
          await db.into(db.tags).insert(TagsCompanion.insert(name: '옛 태그'));
      await db
          .into(db.clipTags)
          .insert(ClipTagsCompanion.insert(clipId: id, tagId: tag));
      return id;
    }

    test('영상을 안 바꾸면 경로·원본·크기 그대로(서버 클립 크기가 0이 되지 않는다)', () async {
      final id = await serverClip();
      await repo.updateMedia(
          clipId: id,
          collectionName: '새',
          clipTitle: '새 제목',
          filePath: '',
          durationMs: 77,
          segments: [_seg(5, '새 구간')],
          tags: ['새 태그', '새 태그']);
      final clip = await only();
      expect(clip.storageBytes, 999);
      expect(clip.filePath, '');
      expect(clip.title, '새 제목');
      expect(clip.durationMs, 77);
      expect(await segmentTexts(id), ['새 구간'], reason: '구간은 통째로 바꾼다');
      expect(await tagNames(id), {'새 태그'});
      final col = await db.collectionsDao.findById(clip.collectionId!);
      expect([col!.name, col.storageMode], ['새', 'server'],
          reason: '클립 저장 방식 범위로');
    });

    test('빠져나간 콜렉션이 비면 치운다(원격도)', () async {
      final id = await serverClip();
      final old = (await only()).collectionId!;
      await repo.updateMedia(
          clipId: id,
          collectionName: '새',
          clipTitle: 't',
          filePath: '',
          durationMs: 1,
          segments: const [],
          tags: null);
      expect(coordinator.deleted, [old]);
      expect(await db.collectionsDao.findById(old), isNull);
      expect(await tagNames(id), {'옛 태그'}, reason: '태그를 안 주면 그대로');
    });

    test('영상을 바꾸면 경로·원본·크기를 새 파일로, 저장 방식도 준 대로', () async {
      final id = await serverClip();
      await repo.updateMedia(
          clipId: id,
          collectionName: null,
          clipTitle: 't',
          filePath: video,
          durationMs: 1,
          segments: const [],
          tags: null,
          storageMode: 'local');
      final clip = await only();
      expect([
        clip.filePath,
        clip.sourceFilePath,
        clip.storageBytes,
        clip.storageMode
      ], [
        video,
        video,
        6,
        'local'
      ]);
      expect(thumbs.calls.last, video);
    });
  });

  group('보이는 클립 고르기', () {
    test('콜렉션별(null이면 미분류)·여럿·개수, id 순, 지금 계정에 보이는 것만', () async {
      final a = (await db.collectionsDao.findOrCreate('A', 'local')).id;
      final b = (await db.collectionsDao.findOrCreate('B', 'local')).id;
      Future<int> add(int? col, {String scope = 'device', String? key}) =>
          db.into(db.clips).insert(ClipsCompanion.insert(
              title: 'c',
              filePath: '',
              durationMs: 1,
              collectionId: Value(col),
              ownerScope: Value(scope),
              ownerKey: Value(key)));
      final inA2 = await add(a);
      final inA1 = await add(a);
      await add(a, scope: 'app_account', key: 'u2');
      final inB = await add(b);
      final loose = await add(null);

      expect([for (final c in await repo.getVisibleClipsForCollection(a)) c.id],
          [inA2, inA1]);
      expect(
          [for (final c in await repo.getVisibleClipsForCollection(null)) c.id],
          [loose]);
      expect([
        for (final c in await repo.getVisibleClipsForCollections([a, b])) c.id
      ], [
        inA2,
        inA1,
        inB
      ]);
      expect(await repo.countVisibleClipsInCollection(a), 2);
    });
  });
}
