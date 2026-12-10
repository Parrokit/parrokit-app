// 클립 옮기기에서 '지금 계정'에 매인 길(정리 잡 반복 196).
//
// `clip_migration_repository_impl.dart`는 335줄 중 2줄만 테스트에서 돌았다. 여섯 자리가
// `FirebaseAuth.instance`를 직접 읽어 테스트에서 만들 수가 없었다. 반복 196에서
// `currentUid`를 받게 하고(기본값은 그대로) 계정에 매인 길을 묶는다:
// - 로그인 안 했으면 **아무 데도 부르지 않는다**(남의 것·빈 계정으로 당겨 오지 않는다)
// - 로그인했으면 **그 계정 id를 그대로** 넘긴다
// - 기기로 옮기기의 앞 문턱(이미 기기 것, 로그인 없음, 원격 원본 없음)
//
// 실행: flutter test test/core/domain/collection_clip/clip_migration_account_test.dart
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
import 'package:parrokit/core/infrastructure/services/cloud/google_drive_storage_service.dart';
import 'package:parrokit/core/domain/collection_clip/data/services/storage_quota_service.dart';
import 'package:parrokit/data/local/app_database.dart';

/// 무엇을 불렀는지 적는다. 이 테스트가 안 쓰는 것은 부르면 넘어진다.
final _calls = <String>[];

class _Drive extends GoogleDriveStorageService {
  String? account;
  @override
  Future<String?> currentAccountKey() async => account;
}

class _FileSync implements ClipFileSyncDatasource {
  @override
  Future<void> clearCacheForOwner(
          {required String ownerScope, required String ownerKey}) async =>
      _calls.add('clearCache $ownerScope $ownerKey');
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _RemoteSync implements ClipRemoteLibrarySyncDatasource {
  @override
  Future<int> pullServerClips(String uid) async {
    _calls.add('pullServerClips $uid');
    return 3;
  }

  @override
  Future<int> pullCloudClips(String accountKey) async {
    _calls.add('pullCloudClips $accountKey');
    return 4;
  }

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _Coordinator implements LibraryEntitySyncCoordinator {
  @override
  Future<int> pullServer(String uid) async {
    _calls.add('pullServer $uid');
    return 5;
  }

  @override
  Future<int> pullCloud() async {
    _calls.add('pullCloud');
    return 6;
  }

  @override
  Future<int> reconcileServerAfterClips(String uid) async {
    _calls.add('reconcileServer $uid');
    return 7;
  }

  @override
  Future<int> reconcileCloudAfterClips() async {
    _calls.add('reconcileCloud');
    return 8;
  }

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _Unused
    implements
        ClipThumbnailDatasource,
        CollectionGroupMirrorDatasource,
        ClipFirestoreMetadataDatasource,
        ClipCloudMetadataDatasource,
        ClipDetailQueryDatasource,
        RemoteDocIdResolver,
        StorageQuotaService {
  @override
  dynamic noSuchMethod(Invocation i) =>
      throw UnsupportedError('${i.memberName}은 이 테스트에서 부르면 안 된다');
}

void main() {
  late AppDatabase db;
  late _Drive drive;
  String? uid;
  late ClipMigrationRepositoryImpl repo;

  setUp(() {
    _calls.clear();
    db = AppDatabase.withExecutor(NativeDatabase.memory());
    drive = _Drive();
    uid = null;
    final unused = _Unused();
    repo = ClipMigrationRepositoryImpl(
      db: db,
      sourceRefDatasource:
          ClipSourceRefDatasource(db, drive, currentUid: () => uid),
      thumbnailDatasource: unused,
      fileSyncDatasource: _FileSync(),
      collectionGroupMirrorDatasource: unused,
      remoteLibrarySyncDatasource: _RemoteSync(),
      firestoreMetadataDatasource: unused,
      cloudMetadataDatasource: unused,
      detailQueryDatasource: unused,
      remoteDocIdResolver: unused,
      googleDriveStorageService: drive,
      libraryEntitySyncCoordinator: _Coordinator(),
      storageQuotaService: unused,
      currentUid: () => uid,
    );
  });

  tearDown(() => db.close());

  group('로그인 안 했으면 아무 데도 안 부른다', () {
    test('서버·드라이브 당겨 오기·맞추기·캐시 비우기', () async {
      expect(await repo.pullServerClipsForCurrentAccount(), 0);
      expect(await repo.pullCloudClipsForCurrentAccount(), 0);
      expect(await repo.pullServerLibraryStructureForCurrentAccount(), 0);
      expect(await repo.pullCloudLibraryStructureForCurrentAccount(), 0);
      expect(await repo.reconcileServerLibraryStructureForCurrentAccount(), 0);
      expect(await repo.reconcileCloudLibraryStructureForCurrentAccount(), 0);
      await repo.clearCachedFilesForCurrentAccount();
      expect(_calls, isEmpty);
    });
  });

  group('로그인했으면 그 계정으로', () {
    test('앱 계정 길은 uid를, 드라이브 길은 드라이브 계정이 있을 때만', () async {
      uid = 'u1';
      drive.account = 'me@x';
      expect(await repo.pullServerClipsForCurrentAccount(), 3);
      expect(await repo.pullCloudClipsForCurrentAccount(), 4);
      expect(await repo.pullServerLibraryStructureForCurrentAccount(), 5);
      expect(await repo.pullCloudLibraryStructureForCurrentAccount(), 6);
      expect(await repo.reconcileServerLibraryStructureForCurrentAccount(), 7);
      expect(await repo.reconcileCloudLibraryStructureForCurrentAccount(), 8);
      await repo.clearCachedFilesForCurrentAccount();
      expect(_calls, [
        'pullServerClips u1',
        'pullCloudClips me@x',
        'pullServer u1',
        'pullCloud',
        'reconcileServer u1',
        'reconcileCloud',
        'clearCache ${ClipStorageConstants.ownerScopeAppAccount} u1',
      ]);
    });

    test('앱에만 로그인하고 드라이브는 아니면 드라이브 길은 안 부른다', () async {
      uid = 'u1';
      expect(await repo.pullCloudClipsForCurrentAccount(), 0);
      expect(await repo.pullCloudLibraryStructureForCurrentAccount(), 0);
      expect(await repo.reconcileCloudLibraryStructureForCurrentAccount(), 0);
      expect(_calls, isEmpty);
    });
  });

  group('기기로 옮기기의 앞 문턱', () {
    Future<int> clip(String storageMode, {String? ownerKey}) =>
        db.into(db.clips).insert(ClipsCompanion.insert(
              title: 'c',
              filePath: '',
              durationMs: 1000,
              storageMode: Value(storageMode),
              ownerKey: Value(ownerKey),
            ));

    test('이미 기기 것이면 아무것도 안 하고 끝난다(로그인 없어도)', () async {
      final id = await clip(ClipStorageConstants.storageModeLocal);
      await repo.moveClipToLocal(id);
      expect(_calls, isEmpty);
    });

    test('원격 클립인데 로그인 안 했으면 던지고 아무것도 안 바꾼다', () async {
      final id =
          await clip(ClipStorageConstants.storageModeServer, ownerKey: 'u1');
      // 까닭이 '로그인'이어야 한다 - 뒤의 '원본 없음' 문턱도 던지지만 말이 다르다.
      await expectLater(
          repo.moveClipToLocal(id),
          throwsA(isA<StateError>()
              .having((e) => e.message, 'message', contains('로그인'))));
      final row = await (db.select(db.clips)..where((c) => c.id.equals(id)))
          .getSingle();
      expect(row.storageMode, ClipStorageConstants.storageModeServer);
    });

    test('지금 계정의 원격 원본이 없으면 던지고 아무것도 안 바꾼다', () async {
      uid = 'u1';
      final id =
          await clip(ClipStorageConstants.storageModeServer, ownerKey: 'u1');
      await expectLater(repo.moveClipToLocal(id), throwsStateError);
      final row = await (db.select(db.clips)..where((c) => c.id.equals(id)))
          .getSingle();
      expect(row.storageMode, ClipStorageConstants.storageModeServer);
      expect(_calls, isEmpty);
    });

    test('서버로 옮기기도 로그인 안 했으면 던진다', () async {
      final id = await clip(ClipStorageConstants.storageModeLocal);
      await expectLater(repo.moveClipToServer(id), throwsStateError);
    });
  });
}
