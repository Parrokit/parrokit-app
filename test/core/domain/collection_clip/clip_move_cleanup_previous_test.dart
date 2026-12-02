// 서버 ↔ 드라이브로 옮길 때 **예전 원격 사본을 치우는** 자리(정리 잡 반복 253).
//
// `_cleanupPreviousRemoteSource`는 기기 → 원격 테스트만 있어서 한 번도 안 돌았다(예전이
// 기기면 바로 돌아간다). 여기가 틀리면 둘 중 하나다: 안 치우면 서버·드라이브에 같은 클립이
// 둘 남아 다음 당겨 오기가 둘로 주워 오고, 잘못 치우면 **지금 사본을 지운다.**
//
// - 드라이브 → 서버: 새로 올린 뒤 드라이브 사본을 지운다. 서버 문서는 지우지 않는다(지금 것이다)
// - 서버 → 드라이브: 새로 올린 뒤 R2 사본과 **그 서버 문서**를 지운다
// - 예전 사본 지우기가 엎어져도 옮기기는 끝난다(기록만 남긴다)
// - 끝나면 지금 원격 줄 하나만 남는다
//
// 실행: flutter test test/core/domain/collection_clip/clip_move_cleanup_previous_test.dart
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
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
import 'package:parrokit/core/infrastructure/services/cloud/user_file_storage.dart';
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

class _Storage implements UserFileStorage {
  @override
  Future<UploadedFile> uploadFile(File file,
      {required String path,
      String? contentType,
      void Function(int sent, int total)? onProgress}) async {
    _calls.add('r2 upload $path');
    return UploadedFile(
        path: path, url: 'https://r2/$path', size: await file.length());
  }

  @override
  Future<bool> deleteQuietly({String? path, String? url}) async => true;

  @override
  Future<UploadedFile> uploadBytes(Uint8List bytes,
          {required String path,
          String? contentType,
          void Function(int sent, int total)? onProgress}) =>
      throw UnimplementedError();

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _Drive extends GoogleDriveStorageService {
  @override
  Future<String?> currentAccountKey() async => 'me@x';

  @override
  Future<GoogleDriveUploadResult> uploadClipFile({
    required File file,
    required String fileName,
    required String clipId,
    required String storagePath,
    required String title,
    required int storageBytes,
    required int durationMs,
    required String remoteDocId,
    required String ownerScope,
    GoogleDriveProgressCallback? onProgress,
  }) async {
    _calls.add('drive upload $storagePath');
    return GoogleDriveUploadResult(
      fileId: 'file:$storagePath',
      fileName: fileName,
      folderId: 'folder-$remoteDocId',
      accountKey: 'me@x',
      webViewLink: 'https://drive/$storagePath',
    );
  }

  @override
  Future<GoogleDriveJsonUploadResult> upsertJsonFile({
    required String storagePath,
    required Map<String, dynamic> content,
    Map<String, String>? appProperties,
  }) async =>
      GoogleDriveJsonUploadResult(
          fileId: 'json',
          fileName: 'metadata.json',
          folderId: 'f',
          accountKey: 'me@x');
}

/// 원격 사본 지우기만 가로챈다. 나머지는 진짜 표.
class _Refs extends ClipSourceRefDatasource {
  _Refs(super.db, super.drive, {super.currentUid});
  bool fail = false;
  @override
  Future<void> deleteRemoteLinkSource(ClipSourceRef sourceRef) async {
    if (fail) throw StateError('지우지 못했다');
    _calls.add('deleteRemote ${sourceRef.provider} ${sourceRef.ownerKey}');
  }
}

class _FileSync implements ClipFileSyncDatasource {
  _FileSync(this.path);
  final String path;
  @override
  Future<String> resolveUploadSourcePath(Clip clip) async => path;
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

class _Ids implements RemoteDocIdResolver {
  @override
  String newClipDocId() => 'fresh';
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _Quota implements StorageQuotaService {
  @override
  Future<StorageQuotaResult> check({required int bytes}) async =>
      const StorageQuotaResult(
          allowed: true,
          usedBytes: 0,
          quotaBytes: 100,
          remainingBytes: 100,
          tier: 'free');
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _Coordinator implements LibraryEntitySyncCoordinator {
  @override
  Future<void> deleteCollection(int id) async {}
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _Unused implements ClipRemoteLibrarySyncDatasource {
  @override
  dynamic noSuchMethod(Invocation i) =>
      throw UnsupportedError('${i.memberName}은 이 길에서 부르면 안 된다');
}

void main() {
  late Directory root;
  late AppDatabase db;
  late FakeFirebaseFirestore firestore;
  late _Refs refs;
  late ClipMigrationRepositoryImpl repo;

  setUp(() async {
    _calls.clear();
    root = await Directory.systemTemp.createTemp('move_cleanup');
    PathProviderPlatform.instance = _PathProvider(root.path);
    final videoPath = '${root.path}/video.mp4';
    await File(videoPath).writeAsBytes(List.filled(7, 1));
    db = AppDatabase.withExecutor(NativeDatabase.memory());
    firestore = FakeFirebaseFirestore();
    UserFileStorage.instance = _Storage();
    final drive = _Drive();
    refs = _Refs(db, drive, currentUid: () => 'u1');
    final details = ClipDetailQueryDatasource(db);
    repo = ClipMigrationRepositoryImpl(
      db: db,
      sourceRefDatasource: refs,
      thumbnailDatasource: _Thumb(),
      fileSyncDatasource: _FileSync(videoPath),
      collectionGroupMirrorDatasource: _Mirror(db),
      remoteLibrarySyncDatasource: _Unused(),
      firestoreMetadataDatasource:
          ClipFirestoreMetadataDatasource(db, firestore: firestore),
      cloudMetadataDatasource: ClipCloudMetadataDatasource(db, details),
      detailQueryDatasource: details,
      remoteDocIdResolver: _Ids(),
      googleDriveStorageService: drive,
      libraryEntitySyncCoordinator: _Coordinator(),
      storageQuotaService: _Quota(),
      currentUid: () => 'u1',
    );
  });

  tearDown(() async {
    await db.close();
    await root.delete(recursive: true);
  });

  Future<int> remoteClip({
    required String storageMode,
    required String provider,
    required String scope,
    required String owner,
  }) async {
    final id = await db.into(db.clips).insert(ClipsCompanion.insert(
          title: '제목',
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
        remoteDocId: 'doc1'));
    return id;
  }

  DocumentLike serverDoc() => DocumentLike(firestore
      .collection('users')
      .doc('u1')
      .collection('namespaces')
      .doc('library')
      .collection('clips')
      .doc('doc1'));

  Future<List<String>> remainingRefs() async => [
        for (final r in await db.select(db.clipSourceRefs).get())
          '${r.provider} ${r.ownerKey}'
      ];

  group('드라이브 → 서버', () {
    Future<int> driveClip() => remoteClip(
        storageMode: ClipStorageConstants.storageModeGoogleDrive,
        provider: ClipStorageConstants.providerGoogleDrive,
        scope: ClipStorageConstants.ownerScopeCloudAccount,
        owner: 'me@x');

    test('올린 뒤 드라이브 사본을 지우고, 서버 문서는 남긴다', () async {
      final id = await driveClip();
      await repo.moveClipToServer(id);

      expect(_calls, [
        'r2 upload users/u1/clips/doc1/video.mp4',
        'deleteRemote gdrive me@x',
      ]);
      expect(await serverDoc().exists(), isTrue, reason: '지금 사본이다');
      expect(await remainingRefs(), ['server u1']);
    });

    test('드라이브 사본을 지울 때 서버 문서는 건드리지 않는다', () async {
      // 문서 지우기는 '서버·앱 계정' 사본에만 붙는다. 드라이브 계정 키 아래에 같은 id
      // 문서가 있어도(있을 일은 없다) 지우지 않는다 — 갈래가 섞이지 않는지만 본다.
      final elsewhere = firestore
          .collection('users')
          .doc('me@x')
          .collection('namespaces')
          .doc('library')
          .collection('clips')
          .doc('doc1');
      await elsewhere.set({'title': 'x'});
      await repo.moveClipToServer(await driveClip());
      expect((await elsewhere.get()).exists, isTrue);
    });

    test('드라이브 사본 지우기가 엎어져도 옮기기는 끝난다', () async {
      final id = await driveClip();
      refs.fail = true;
      await repo.moveClipToServer(id);
      final clip = await (db.select(db.clips)..where((c) => c.id.equals(id)))
          .getSingle();
      expect(clip.storageMode, ClipStorageConstants.storageModeServer);
      expect(await remainingRefs(), ['server u1']);
    });
  });

  group('서버 → 드라이브', () {
    Future<int> serverClip() async {
      final id = await remoteClip(
          storageMode: ClipStorageConstants.storageModeServer,
          provider: ClipStorageConstants.providerServer,
          scope: ClipStorageConstants.ownerScopeAppAccount,
          owner: 'u1');
      await serverDoc().ref.set({'title': '제목'});
      return id;
    }

    test('올린 뒤 R2 사본과 그 서버 문서를 지운다', () async {
      final id = await serverClip();
      await repo.moveClipToGoogleDrive(id);

      expect(_calls, [
        'drive upload clips/doc1/video.mp4',
        'deleteRemote server u1',
      ]);
      expect(await serverDoc().exists(), isFalse);
      expect(await remainingRefs(), ['gdrive me@x']);
    });

    test('R2 사본 지우기가 엎어지면 서버 문서도 남지만 옮기기는 끝난다', () async {
      final id = await serverClip();
      refs.fail = true;
      await repo.moveClipToGoogleDrive(id);
      // 지금 동작: 원격 지우기와 문서 지우기가 한 try 안이라, 앞이 엎어지면
      // 문서도 남는다. 다음 당겨 오기가 이 문서를 서버 클립으로 다시 주울 수 있다.
      expect(await serverDoc().exists(), isTrue);
      final clip = await (db.select(db.clips)..where((c) => c.id.equals(id)))
          .getSingle();
      expect(clip.storageMode, ClipStorageConstants.storageModeGoogleDrive);
      expect(await remainingRefs(), ['gdrive me@x']);
    });
  });
}

class DocumentLike {
  DocumentLike(this.ref);
  final dynamic ref;
  Future<bool> exists() async => (await ref.get()).exists as bool;
}
