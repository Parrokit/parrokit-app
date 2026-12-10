// 이 기기 클립을 구글 드라이브로 옮기는 본길과 되돌리기(정리 잡 반복 199).
//
// 서버 쪽(반복 198)과 같은 꼴로 `moveClipToGoogleDrive`를 끝까지 돌린다. 드라이브 쪽
// 되돌리기는 **이번에 만든 폴더를 통째로** 지운다 - 안 지우면 metadata.json이 든 폴더가
// 남아 다음 클라우드 당겨 오기가 그것을 딴 클립으로 주워 온다(중복).
//
// 반복 199에서 '저장 방식' 자리에 '제공자' 상수(`providerGoogleDrive`)를 쓰던 네 곳을
// `storageModeGoogleDrive`로 바로잡았다(값은 둘 다 'gdrive' - 동작 같다). 뜻이 다른 상수가
// 우연히 같은 값이라, 한쪽 값이 바뀌면 드라이브 클립이 '드라이브 것'으로 안 읽힌다.
//
// 실행: flutter test test/core/domain/collection_clip/clip_move_to_drive_test.dart
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:firebase_core/firebase_core.dart' show FirebaseException;
import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in/google_sign_in.dart';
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

class _PathProvider extends PathProviderPlatform
    with MockPlatformInterfaceMixin {
  _PathProvider(this.docs);
  final String docs;
  @override
  Future<String?> getApplicationDocumentsPath() async => docs;
}

/// 드라이브 대신. 올린 것·쓴 JSON·지운 폴더를 적는다.
class _Drive extends GoogleDriveStorageService {
  final uploaded = <String>[];
  final json = <String, (Map<String, dynamic>, Map<String, String>?)>{};
  final deleted = <String>[];
  bool failJson = false;

  /// 있으면 metadata 쓰기에서 이것을 던진다(Firebase 쪽 실패 흉내).
  Object? jsonError;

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
    uploaded.add(storagePath);
    // 실제 서비스처럼 중간 진행률을 보내고, 끝날 때 가짜 총량 (1, 1)도 보낸다.
    onProgress?.call(storageBytes ~/ 2, storageBytes, '올림 $storagePath');
    onProgress?.call(1, 1, '끝 $storagePath');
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
  }) async {
    if (jsonError != null) throw jsonError!;
    if (failJson) throw StateError('metadata를 못 썼다');
    json[storagePath] = (content, appProperties);
    return GoogleDriveJsonUploadResult(
        fileId: 'json',
        fileName: 'metadata.json',
        folderId: 'f',
        accountKey: 'me@x');
  }

  @override
  Future<void> deleteFile(String fileId) async => deleted.add(fileId);

  /// 연결 창을 닫은 것처럼 아무 계정도 안 준다.
  @override
  Future<GoogleSignInAccount?> connect() async => null;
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
  _Thumb(this.path);
  final String path;
  @override
  Future<String?> ensureThumbnailFile(
          {required int clipId,
          required String videoPath,
          String? existingThumbnailPath,
          String? remoteDocId}) async =>
      path;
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
    if (currentCollectionId == null) return null;
    return (await db.collectionsDao.findOrCreate('A', destinationStorageMode))
        .id;
  }

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _Ids implements RemoteDocIdResolver {
  @override
  String newClipDocId() => 'r1';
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
        ClipRemoteLibrarySyncDatasource,
        ClipFirestoreMetadataDatasource,
        StorageQuotaService {
  @override
  dynamic noSuchMethod(Invocation i) =>
      throw UnsupportedError('${i.memberName}은 이 길에서 부르면 안 된다');
}

void main() {
  late Directory root;
  late AppDatabase db;
  late _Drive drive;
  late _Coordinator coordinator;
  late ClipMigrationRepositoryImpl repo;
  late String videoPath;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('move_to_drive');
    PathProviderPlatform.instance = _PathProvider(root.path);
    videoPath = '${root.path}/video.mp4';
    await File(videoPath).writeAsBytes(List.filled(9, 1));
    final thumbPath = '${root.path}/thumb.jpg';
    await File(thumbPath).writeAsBytes(List.filled(2, 1));
    db = AppDatabase.withExecutor(NativeDatabase.memory());
    drive = _Drive();
    coordinator = _Coordinator();
    final details = ClipDetailQueryDatasource(db);
    final unused = _Unused();
    repo = ClipMigrationRepositoryImpl(
      db: db,
      sourceRefDatasource:
          ClipSourceRefDatasource(db, drive, currentUid: () => 'u1'),
      thumbnailDatasource: _Thumb(thumbPath),
      fileSyncDatasource: _FileSync(videoPath),
      collectionGroupMirrorDatasource: _Mirror(db),
      remoteLibrarySyncDatasource: unused,
      firestoreMetadataDatasource: unused,
      cloudMetadataDatasource: ClipCloudMetadataDatasource(db, details),
      detailQueryDatasource: details,
      remoteDocIdResolver: _Ids(),
      googleDriveStorageService: drive,
      libraryEntitySyncCoordinator: coordinator,
      storageQuotaService: unused,
      currentUid: () => 'u1',
    );
  });

  tearDown(() async {
    await db.close();
    await root.delete(recursive: true);
  });

  Future<(int, int)> localClip() async {
    final collection = await db.collectionsDao
        .findOrCreate('A', ClipStorageConstants.storageModeLocal);
    final id = await db.into(db.clips).insert(ClipsCompanion.insert(
        title: '제목',
        filePath: videoPath,
        durationMs: 1234,
        collectionId: Value(collection.id)));
    return (id, collection.id);
  }

  Future<Clip> row(int id) =>
      (db.select(db.clips)..where((c) => c.id.equals(id))).getSingle();

  test('올리고 → metadata.json → 연결·캐시·클립 줄을 드라이브 것으로 → 빈 콜렉션 치운다', () async {
    final (id, oldCollection) = await localClip();
    await repo.moveClipToGoogleDrive(id);

    expect(drive.uploaded, ['clips/r1/video.mp4', 'clips/r1/thumbnail.jpg']);
    final (content, props) = drive.json['clips/r1/metadata.json']!;
    expect(content['storageMode'], ClipStorageConstants.storageModeGoogleDrive);
    expect(content['ownerKey'], 'me@x');
    expect(content['storageBytes'], 9);
    expect(content['thumbnailStoragePath'], 'clips/r1/thumbnail.jpg');
    expect(props!['storageMode'], ClipStorageConstants.storageModeGoogleDrive);
    expect(props['remoteDocId'], 'r1');
    expect(drive.deleted, isEmpty);

    final ref = (await db.select(db.clipSourceRefs).get()).single;
    expect([ref.provider, ref.ownerScope, ref.ownerKey, ref.remoteDocId],
        ['gdrive', 'cloud_account', 'me@x', 'r1']);
    expect(ref.cloudFolderId, 'folder-r1');
    expect(ref.metadataPath, 'clips/r1/metadata.json');
    // 썸네일을 올렸으면 그 자리를 연결에 적는다(`thumbnailResult == null ? null`).
    // `!=`로 바꿔도 통과했다(정리 잡 반복 697).
    expect(ref.thumbnailStoragePath, 'clips/r1/thumbnail.jpg');
    expect((await db.select(db.clipCacheEntries).get()).single.filePath,
        videoPath);

    final clip = await row(id);
    expect(clip.storageMode, ClipStorageConstants.storageModeGoogleDrive);
    expect(clip.ownerScope, ClipStorageConstants.ownerScopeCloudAccount);
    expect(clip.ownerKey, 'me@x');
    expect(clip.filePath, '');
    expect(clip.storageBytes, 9);
    expect(coordinator.deleted, [oldCollection]);
  });

  // 영상(9)과 썸네일(2)을 **합친 하나의 진행률**(11)로 알린다. 파일마다 0부터
  // 다시 세면 막대가 두 번 되돌아가는 것처럼 보이고, 서비스가 끝에 보내는 가짜
  // 총량 (1, 1)을 그대로 넘기면 막대가 100%로 튀었다가 돌아온다(정리 잡 반복 444).
  // 옆 클립은 그대로(정리 잡 반복 923). 위 테스트는 클립이 하나뿐이라 클립 줄 고치기의
  // `..where(id)`를 빼도 통과했다 - 빠지면 **클립 하나를 드라이브로 옮기는데 기기의
  // 모든 클립이 드라이브 것(빈 경로)으로 바뀐다.**
  test('클립 하나를 옮겨도 옆의 기기 클립은 기기 것 그대로', () async {
    final sideFolder = await db.collectionsDao
        .findOrCreate('B', ClipStorageConstants.storageModeLocal);
    final side = await db.into(db.clips).insert(ClipsCompanion.insert(
        title: '옆',
        filePath: '/docs/side.mp4',
        durationMs: 1,
        collectionId: Value(sideFolder.id)));
    final (id, _) = await localClip();

    await repo.moveClipToGoogleDrive(id);

    final after = await row(side);
    expect(
        [after.storageMode, after.ownerScope, after.filePath, after.collectionId],
        [
          ClipStorageConstants.storageModeLocal,
          'device',
          '/docs/side.mp4',
          sideFolder.id
        ]);
  });

  test('진행률은 두 파일을 합쳐 하나로 세고 가짜 총량 (1, 1)은 거른다', () async {
    final (id, _) = await localClip();
    final seen = <(int, int, String)>[];
    await repo.moveClipToGoogleDrive(id,
        onProgress: (current, total, message) =>
            seen.add((current, total, message)));
    expect(seen, [
      (0, 0, 'Google Drive 연결을 확인하고 있어요'),
      (4, 11, '올림 clips/r1/video.mp4'),
      (9 + 1, 11, '올림 clips/r1/thumbnail.jpg'),
      (11, 11, '저장 정보를 정리하고 있어요'),
    ]);
  });

  test('올린 뒤 엎어지면(Error여도) 이번에 만든 폴더를 통째로 지우고 클립은 그대로', () async {
    drive.failJson = true;
    final (id, oldCollection) = await localClip();
    await expectLater(repo.moveClipToGoogleDrive(id), throwsStateError);
    expect(drive.deleted, ['folder-r1']);
    final clip = await row(id);
    expect(clip.storageMode, ClipStorageConstants.storageModeLocal);
    expect(clip.filePath, videoPath);
    expect(await db.select(db.clipSourceRefs).get(), isEmpty);
    expect(await db.collectionsDao.findById(oldCollection), isNotNull);
  });

  // Firebase 예외는 따로 잡는 갈래(code를 로그에 남긴다)로 간다. 그 갈래도
  // 이번에 만든 폴더를 지우고 같은 예외를 그대로 던져야 한다(정리 잡 반복 443).
  test('올린 뒤 Firebase가 엎어져도 이번에 만든 폴더를 지우고 그 예외를 그대로 던진다', () async {
    final failure =
        FirebaseException(plugin: 'cloud_firestore', code: 'unavailable');
    drive.jsonError = failure;
    final (id, oldCollection) = await localClip();
    await expectLater(repo.moveClipToGoogleDrive(id), throwsA(same(failure)));
    expect(drive.deleted, ['folder-r1']);
    final clip = await row(id);
    expect(clip.storageMode, ClipStorageConstants.storageModeLocal);
    expect(clip.filePath, videoPath);
    expect(await db.select(db.clipSourceRefs).get(), isEmpty);
    expect(await db.collectionsDao.findById(oldCollection), isNotNull);
  });

  // 서버 쪽 '올릴 파일이 없으면 올리기 전에 던진다'의 드라이브 짝(정리 잡 반복 445).
  // 늦게 알아채면 폴더부터 만들고 엎어져 치울 거리가 생긴다.
  test('올릴 파일이 없으면 올리기 전에 던지고 아무것도 안 바꾼다', () async {
    final (id, oldCollection) = await localClip();
    await File(videoPath).delete();
    final seen = <String>[];
    await expectLater(
        repo.moveClipToGoogleDrive(id,
            onProgress: (_, __, message) => seen.add(message)),
        throwsStateError);
    expect(drive.uploaded, isEmpty);
    expect(drive.json, isEmpty);
    expect(drive.deleted, isEmpty);
    expect(seen, isEmpty, reason: '연결 확인 알림보다 먼저 막는다');
    final clip = await row(id);
    expect(clip.storageMode, ClipStorageConstants.storageModeLocal);
    expect(clip.collectionId, oldCollection);
    expect(await db.select(db.clipSourceRefs).get(), isEmpty);
  });

  test('이미 드라이브에 있고 지금 계정 연결이 있으면 아무것도 안 한다', () async {
    final id = await db.into(db.clips).insert(ClipsCompanion.insert(
        title: 'c',
        filePath: '',
        durationMs: 1,
        storageMode: const Value('gdrive'),
        ownerScope: const Value('cloud_account'),
        ownerKey: const Value('me@x')));
    await db.into(db.clipSourceRefs).insert(ClipSourceRefsCompanion.insert(
        clipId: id,
        provider: 'gdrive',
        ownerScope: 'cloud_account',
        ownerKey: 'me@x',
        remoteDocId: 'old'));
    await repo.moveClipToGoogleDrive(id);
    expect(drive.uploaded, isEmpty);
  });

  // 연결 창을 닫으면(계정 없음) 던진다(`account == null`). 아무도 안 봐서 `!=`로
  // 바꿔도 통과했다(정리 잡 반복 697) - 그러면 취소했는데 연결된 것처럼 넘어가고,
  // 연결에 성공하면 오히려 던진다.
  test('드라이브 연결 창을 닫으면 취소로 던진다', () async {
    await expectLater(repo.connectGoogleDrive(), throwsA(isA<StateError>()));
  });

  test('저장 방식 자리에는 저장 방식 상수를 쓴다(뜻이 다른 같은 값 상수를 섞지 않는다)', () {
    final offenders = <String>[
      for (final entity in Directory('lib').listSync(recursive: true))
        if (entity is File && entity.path.endsWith('.dart'))
          for (final line in entity.readAsLinesSync())
            if (!line.trimLeft().startsWith('//') &&
                RegExp(r'[sS]torageMode\b[^\n]*ClipStorageConstants\.provider')
                    .hasMatch(line))
              '${entity.path}: ${line.trim()}',
    ];
    expect(offenders, isEmpty);
  });
}
