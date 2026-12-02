// 원격 클립을 이 기기로 옮기는 본길(정리 잡 반복 197).
//
// 반복 196에서 계정을 받게 한 뒤 처음으로 `moveClipToLocal`을 끝까지 돌린다. **데이터가
// 옮겨지는 길**이다: 원본을 받고, 원격 파일·문서를 지우고, 클립 줄을 기기 것으로 바꾸고,
// 원격 연결 줄을 모두 지우고, 비게 된 원격 콜렉션을 치운다. 순서나 한 칸이 틀리면 원격은
// 지웠는데 클립은 원격 것으로 남거나, 다른 계정의 연결이 남아 다시 보인다.
//
// 지금 동작을 그대로 못 박는다(이름에 '지금 동작'이라 적은 것은 고칠지 사용자 몫).
//
// 실행: flutter test test/core/domain/collection_clip/clip_move_to_local_test.dart
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/domain/collection_clip/data/constants/clip_storage_constants.dart';
import 'package:parrokit/core/domain/collection_clip/data/datasources/clip_cloud_metadata_datasource.dart';
import 'package:parrokit/core/domain/collection_clip/data/datasources/clip_detail_query_datasource.dart';
import 'package:parrokit/core/domain/collection_clip/data/datasources/clip_file_sync_datasource.dart';
import 'package:parrokit/core/domain/collection_clip/data/datasources/clip_firestore_metadata_datasource.dart';
import 'package:parrokit/core/domain/collection_clip/data/datasources/clip_remote_library_sync_datasource.dart';
import 'package:parrokit/core/domain/collection_clip/data/datasources/clip_source_ref_datasource.dart';
import 'package:parrokit/core/domain/collection_clip/data/datasources/clip_thumbnail_datasource.dart';
import 'package:parrokit/core/domain/collection_clip/data/datasources/collection_group_mirror_datasource.dart';
import 'package:parrokit/core/domain/collection_clip/data/datasources/library_entity_sync_coordinator.dart';
import 'package:parrokit/core/domain/collection_clip/data/datasources/remote_doc_id_resolver.dart';
import 'package:parrokit/core/domain/collection_clip/data/repositories/clip_migration_repository_impl.dart';
import 'package:parrokit/core/domain/collection_clip/data/services/storage_quota_service.dart';
import 'package:parrokit/core/infrastructure/services/cloud/google_drive_storage_service.dart';
import 'package:parrokit/data/local/app_database.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

final _calls = <String>[];

class _PathProvider extends PathProviderPlatform
    with MockPlatformInterfaceMixin {
  _PathProvider(this.docs);
  final String docs;
  @override
  Future<String?> getApplicationDocumentsPath() async => docs;
}

class _Drive extends GoogleDriveStorageService {
  @override
  Future<String?> currentAccountKey() async => 'me@x';
}

/// 원격 파일 지우기만 가로챈다(진짜는 R2·드라이브를 부른다). 나머지는 진짜 표.
class _Refs extends ClipSourceRefDatasource {
  _Refs(super.db, super.drive, {super.currentUid});
  @override
  Future<void> deleteRemoteLinkSource(ClipSourceRef sourceRef) async =>
      _calls.add('deleteRemote ${sourceRef.provider} ${sourceRef.remoteDocId}');
}

class _FileSync implements ClipFileSyncDatasource {
  _FileSync(this.path);
  final String path;
  @override
  Future<String> ensureLocalSourcePath(
      {required Clip target, required ClipSourceRef sourceRef}) async {
    _calls.add('download ${sourceRef.remoteDocId}');
    return path;
  }

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _Thumb implements ClipThumbnailDatasource {
  @override
  Future<String?> ensureThumbnailFile(
          {required int clipId,
          required String videoPath,
          String? existingThumbnailPath,
          String? remoteDocId}) async =>
      '/thumb-$clipId.jpg';
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _Mirror implements CollectionGroupMirrorDatasource {
  _Mirror(this.db);
  @override
  final AppDatabase db;
  @override
  Future<int?> mirrorCollectionForClip(
      {required int? currentCollectionId,
      required String destinationStorageMode}) async {
    _calls.add('mirror $destinationStorageMode');
    if (currentCollectionId == null) return null;
    return (await db.collectionsDao.findOrCreate('A', destinationStorageMode))
        .id;
  }

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _Meta implements ClipFirestoreMetadataDatasource {
  @override
  Future<void> deleteLibraryClipDoc(String uid, String docId) async =>
      _calls.add('deleteDoc $uid $docId');
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _Coordinator implements LibraryEntitySyncCoordinator {
  @override
  Future<void> deleteCollection(int id) async =>
      _calls.add('deleteRemoteCollection');
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _Unused
    implements
        ClipCloudMetadataDatasource,
        ClipDetailQueryDatasource,
        RemoteDocIdResolver,
        ClipRemoteLibrarySyncDatasource,
        StorageQuotaService {
  @override
  dynamic noSuchMethod(Invocation i) =>
      throw UnsupportedError('${i.memberName}은 이 길에서 부르면 안 된다');
}

void main() {
  late Directory root;
  late AppDatabase db;
  late ClipMigrationRepositoryImpl repo;
  late String videoPath;

  setUp(() async {
    _calls.clear();
    root = await Directory.systemTemp.createTemp('move_to_local');
    PathProviderPlatform.instance = _PathProvider(root.path);
    videoPath = '${root.path}/video.mp4';
    await File(videoPath).writeAsBytes(List.filled(5, 1));
    db = AppDatabase.withExecutor(NativeDatabase.memory());
    final unused = _Unused();
    final drive = _Drive();
    repo = ClipMigrationRepositoryImpl(
      db: db,
      sourceRefDatasource: _Refs(db, drive, currentUid: () => 'u1'),
      thumbnailDatasource: _Thumb(),
      fileSyncDatasource: _FileSync(videoPath),
      collectionGroupMirrorDatasource: _Mirror(db),
      remoteLibrarySyncDatasource: unused,
      firestoreMetadataDatasource: _Meta(),
      cloudMetadataDatasource: unused,
      detailQueryDatasource: unused,
      remoteDocIdResolver: unused,
      googleDriveStorageService: drive,
      libraryEntitySyncCoordinator: _Coordinator(),
      storageQuotaService: unused,
      currentUid: () => 'u1',
    );
  });

  tearDown(() async {
    await db.close();
    await root.delete(recursive: true);
  });

  /// 원격 콜렉션 'A' 안의 원격 클립 하나. 다른 계정 연결과 받아 둔 캐시도 둔다.
  Future<(int clipId, int collectionId)> remoteClip({
    required String storageMode,
    required String provider,
    required String scope,
    required String owner,
  }) async {
    final collection = await db.collectionsDao.findOrCreate('A', storageMode);
    final id = await db.into(db.clips).insert(ClipsCompanion.insert(
          title: 'c',
          filePath: '',
          durationMs: 1000,
          collectionId: Value(collection.id),
          storageMode: Value(storageMode),
          ownerScope: Value(scope),
          ownerKey: Value(owner),
        ));
    for (final key in [owner, 'other']) {
      await db.into(db.clipSourceRefs).insert(ClipSourceRefsCompanion.insert(
          clipId: id,
          provider: provider,
          ownerScope: scope,
          ownerKey: key,
          remoteDocId: 'doc-$key'));
      await db.into(db.clipCacheEntries).insert(
          ClipCacheEntriesCompanion.insert(
              clipId: id,
              provider: provider,
              ownerScope: scope,
              ownerKey: key,
              filePath: '/cache/$key'));
    }
    return (id, collection.id);
  }

  Future<Clip> row(int id) =>
      (db.select(db.clips)..where((c) => c.id.equals(id))).getSingle();

  test('서버 클립: 받고 → 원격 지우고 → 기기 것으로 바꾸고 → 빈 콜렉션 치운다', () async {
    final (id, oldCollection) = await remoteClip(
        storageMode: ClipStorageConstants.storageModeServer,
        provider: ClipStorageConstants.providerServer,
        scope: ClipStorageConstants.ownerScopeAppAccount,
        owner: 'u1');
    final progress = <String>[];

    await repo.moveClipToLocal(id, onProgress: (_, __, m) => progress.add(m));

    // 순서: 받기가 먼저, 원격 지우기는 받은 뒤.
    expect(_calls, [
      'download doc-u1',
      'deleteRemote server doc-u1',
      'deleteDoc u1 doc-u1',
      'mirror local',
      'deleteRemoteCollection',
    ]);
    expect(progress, ['원본 영상을 내려받고 있어요', '내 기기에 정리하고 있어요']);

    final clip = await row(id);
    expect(clip.storageMode, ClipStorageConstants.storageModeLocal);
    expect(clip.ownerScope, ClipStorageConstants.ownerScopeDevice);
    expect(clip.filePath, videoPath);
    expect(clip.sourceFilePath, videoPath);
    expect(clip.storageBytes, 5);
    expect(clip.thumbnailFilePath, '/thumb-$id.jpg');
    final local = await db.collectionsDao
        .findByNameAndStorageMode('A', ClipStorageConstants.storageModeLocal);
    expect(clip.collectionId, local!.id);

    // 다른 계정 것까지 원격 연결·캐시 줄이 모두 지워진다.
    expect(await db.select(db.clipSourceRefs).get(), isEmpty);
    expect(await db.select(db.clipCacheEntries).get(), isEmpty);
    // 비게 된 원격 콜렉션은 이 기기에서도 사라진다.
    expect(await db.collectionsDao.findById(oldCollection), isNull);
  });

  test('지금 동작: 기기 것이 돼도 주인 키(ownerKey)는 지우지 않는다', () async {
    final (id, _) = await remoteClip(
        storageMode: ClipStorageConstants.storageModeServer,
        provider: ClipStorageConstants.providerServer,
        scope: ClipStorageConstants.ownerScopeAppAccount,
        owner: 'u1');
    await repo.moveClipToLocal(id);
    // `ownerKey: Value.absent()` - 범위는 기기로 바뀌지만 키는 남는다. 기기 범위는
    // 키를 보지 않아서(`isOwnedByCurrentAccount`) 지금은 드러나지 않는다.
    expect((await row(id)).ownerKey, 'u1');
  });

  test('드라이브 클립은 서버 문서를 지우지 않는다', () async {
    final (id, _) = await remoteClip(
        storageMode: ClipStorageConstants.storageModeGoogleDrive,
        provider: ClipStorageConstants.providerGoogleDrive,
        scope: ClipStorageConstants.ownerScopeCloudAccount,
        owner: 'me@x');
    await repo.moveClipToLocal(id);
    expect(_calls, isNot(contains(startsWith('deleteDoc'))));
    expect(_calls, contains('deleteRemote gdrive doc-me@x'));
    expect((await row(id)).storageMode, ClipStorageConstants.storageModeLocal);
  });

  test('콜렉션에 다른 클립이 남아 있으면 치우지 않는다', () async {
    final (id, oldCollection) = await remoteClip(
        storageMode: ClipStorageConstants.storageModeServer,
        provider: ClipStorageConstants.providerServer,
        scope: ClipStorageConstants.ownerScopeAppAccount,
        owner: 'u1');
    await db.into(db.clips).insert(ClipsCompanion.insert(
        title: 'stay',
        filePath: '',
        durationMs: 1,
        collectionId: Value(oldCollection),
        storageMode: const Value('server')));
    await repo.moveClipToLocal(id);
    expect(_calls, isNot(contains('deleteRemoteCollection')));
    expect(await db.collectionsDao.findById(oldCollection), isNotNull);
  });
}
