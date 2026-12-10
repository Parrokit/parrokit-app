// 구글 드라이브 연결 끊기: 드라이브 클립을 모두 기기로 옮긴 **뒤에** 끊는다(정리 잡 반복 252).
//
// `disconnectGoogleDriveAfterLocalMove`와 그 안의 '모두 옮기기'가 테스트에서 돌지 않았다.
// 차례가 바뀌어 먼저 끊으면 드라이브 클립을 받아 올 길이 없어 **이 기기에서 사라진다.**
//
// - 지금 계정의 드라이브 클립을 하나씩 기기로 옮기고 진행을 알린 뒤, 그 계정의 캐시를
//   치우고, 마지막에 끊는다
// - 옮길 것이 없으면 '없어요'를 알리고 그래도 끊는다
// - 계정 키를 모르면 캐시는 안 치우고 끊는다
// - 한 클립 옮기기가 엎어지면 끊지 않는다
// - 캐시 용량·개수는 지금 계정 것만 센다
//
// 실행: flutter test test/core/domain/collection_clip/clip_drive_disconnect_test.dart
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
import 'package:parrokit/features/collection/shared/drive_disconnect.dart';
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
  String? accountKey = 'me@x';
  bool linked = true;

  @override
  Future<String?> currentAccountKey() async => accountKey;
  @override
  Future<bool> hasConnectedAccount() async => linked;
  @override
  Future<void> disconnect() async => _calls.add('disconnect');
}

class _Refs extends ClipSourceRefDatasource {
  _Refs(super.db, super.drive, {super.currentUid});
  @override
  Future<void> deleteRemoteLinkSource(ClipSourceRef sourceRef) async =>
      _calls.add('deleteRemote ${sourceRef.remoteDocId}');
}

class _FileSync implements ClipFileSyncDatasource {
  _FileSync(this.path);
  final String path;
  String? failFor;

  @override
  Future<String> ensureLocalSourcePath(
      {required Clip target, required ClipSourceRef sourceRef}) async {
    if (sourceRef.remoteDocId == failFor) throw StateError('받지 못했다');
    _calls.add('download ${sourceRef.remoteDocId}');
    return path;
  }

  @override
  Future<void> clearCacheForOwner(
          {required String ownerScope, required String ownerKey}) async =>
      _calls.add('clearCache $ownerScope $ownerKey');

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
      null;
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
          required String destinationStorageMode}) async =>
      null;
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _Coordinator implements LibraryEntitySyncCoordinator {
  @override
  Future<void> deleteCollection(int id) async {}
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _Unused
    implements
        ClipCloudMetadataDatasource,
        ClipDetailQueryDatasource,
        ClipFirestoreMetadataDatasource,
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
  late _Drive drive;
  late _FileSync fileSync;
  late ClipMigrationRepositoryImpl repo;

  setUp(() async {
    _calls.clear();
    root = await Directory.systemTemp.createTemp('drive_disconnect');
    PathProviderPlatform.instance = _PathProvider(root.path);
    final videoPath = '${root.path}/video.mp4';
    await File(videoPath).writeAsBytes(List.filled(5, 1));
    db = AppDatabase.withExecutor(NativeDatabase.memory());
    final unused = _Unused();
    drive = _Drive();
    fileSync = _FileSync(videoPath);
    repo = ClipMigrationRepositoryImpl(
      db: db,
      sourceRefDatasource: _Refs(db, drive, currentUid: () => 'u1'),
      thumbnailDatasource: _Thumb(),
      fileSyncDatasource: fileSync,
      collectionGroupMirrorDatasource: _Mirror(db),
      remoteLibrarySyncDatasource: unused,
      firestoreMetadataDatasource: unused,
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

  /// [owner] 계정의 원격 클립 하나(연결·캐시 줄 하나씩).
  Future<int> remoteClip(String doc,
      {String storageMode = ClipStorageConstants.storageModeGoogleDrive,
      String provider = ClipStorageConstants.providerGoogleDrive,
      String scope = ClipStorageConstants.ownerScopeCloudAccount,
      String owner = 'me@x',
      int bytes = 0}) async {
    // 캐시 세기는 파일이 디스크에 있는 줄만 센다(5차 363). 진짜 파일을 둔다.
    final cachePath = '${root.path}/cache_$doc';
    await File(cachePath).writeAsBytes(const [1]);
    final id = await db.into(db.clips).insert(ClipsCompanion.insert(
          title: doc,
          filePath: '',
          durationMs: 1000,
          storageMode: Value(storageMode),
          ownerScope: Value(scope),
          ownerKey: Value(owner),
        ));
    await db.into(db.clipSourceRefs).insert(ClipSourceRefsCompanion.insert(
        clipId: id,
        provider: provider,
        ownerScope: scope,
        ownerKey: owner,
        remoteDocId: doc));
    await db.into(db.clipCacheEntries).insert(ClipCacheEntriesCompanion.insert(
        clipId: id,
        provider: provider,
        ownerScope: scope,
        ownerKey: owner,
        filePath: cachePath,
        storageBytes: Value(bytes)));
    return id;
  }

  Future<String> modeOf(int id) async =>
      ((db.select(db.clips)..where((c) => c.id.equals(id))).getSingle())
          .then((c) => c.storageMode);

  group('끊기', () {
    test('지금 계정 드라이브 클립을 모두 옮긴 뒤 캐시를 치우고 마지막에 끊는다', () async {
      final a = await remoteClip('d1');
      final b = await remoteClip('d2');
      final other = await remoteClip('d3', owner: 'someone@else');
      final progress = <(int, int, String)>[];

      await repo.disconnectGoogleDriveAfterLocalMove(
          onProgress: (c, t, m) => progress.add((c, t, m)));

      // 새 것부터(id 내림차순) 옮긴다.
      expect(_calls, [
        'download d2',
        'deleteRemote d2',
        'download d1',
        'deleteRemote d1',
        'clearCache cloud_account me@x',
        'disconnect',
      ]);
      final moving =
          progress.where((p) => p.$3 == driveMovingToDeviceMessage).toList();
      expect(moving.map((p) => (p.$1, p.$2)), [(0, 2), (1, 2), (1, 2), (2, 2)]);
      expect(await modeOf(a), ClipStorageConstants.storageModeLocal);
      expect(await modeOf(b), ClipStorageConstants.storageModeLocal);
      // 다른 계정의 드라이브 클립은 이 계정이 옮기지 않는다.
      expect(await modeOf(other), ClipStorageConstants.storageModeGoogleDrive);
    });

    test('옮길 것이 없으면 없다고 알리고 그래도 끊는다', () async {
      final progress = <(int, int, String)>[];
      await repo.disconnectGoogleDriveAfterLocalMove(
          onProgress: (c, t, m) => progress.add((c, t, m)));
      expect(progress, [(0, 0, '옮길 Google Drive 파일이 없어요.')]);
      expect(_calls, ['clearCache cloud_account me@x', 'disconnect']);
    });

    test('계정 키를 모르면 캐시는 안 치우고 끊는다', () async {
      drive.accountKey = null;
      await repo.disconnectGoogleDriveAfterLocalMove();
      expect(_calls, ['disconnect']);
    });

    test('한 클립 옮기기가 엎어지면 끊지 않는다', () async {
      await remoteClip('d1');
      await remoteClip('d2');
      fileSync.failFor = 'd1';
      await expectLater(
          repo.disconnectGoogleDriveAfterLocalMove(), throwsStateError);
      expect(_calls, isNot(contains('disconnect')));
      expect(_calls, isNot(contains(startsWith('clearCache'))));
    });
  });

  group('캐시 세기', () {
    test('지금 계정 것만 용량·개수로 센다', () async {
      await remoteClip('d1', bytes: 100);
      await remoteClip('s1',
          storageMode: ClipStorageConstants.storageModeServer,
          provider: ClipStorageConstants.providerServer,
          scope: ClipStorageConstants.ownerScopeAppAccount,
          owner: 'u1',
          bytes: 20);
      await remoteClip('x', owner: 'someone@else', bytes: 999);
      expect(await repo.getCachedRemoteStorageUsedBytes(), 120);
      expect(await repo.getCachedRemoteClipCount(), 2);
    });

    test('파일이 사라진 캐시 줄은 세지 않는다', () async {
      await remoteClip('d1', bytes: 100);
      await File('${root.path}/cache_d1').delete();
      expect(await repo.getCachedRemoteClipCount(), 0);
    });

    test('드라이브 계정을 모르면 드라이브 캐시는 안 센다', () async {
      drive.accountKey = null;
      await remoteClip('d1', bytes: 100);
      expect(await repo.getCachedRemoteStorageUsedBytes(), 0);
      expect(await repo.getCachedRemoteClipCount(), 0);
    });
  });

  test('연결 여부는 드라이브 서비스에 묻는다', () async {
    expect(await repo.hasGoogleDriveLinked(), isTrue);
    drive.linked = false;
    expect(await repo.hasGoogleDriveLinked(), isFalse);
  });
}
