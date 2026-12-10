// 원격 사본 지우기: 서버(R2)·드라이브에서 무엇을 지우는가(정리 잡 반복 266).
//
// `ClipSourceRefDatasource.deleteRemoteLinkSource`는 클립 지우기·기기로 옮기기·저장 방식 바꾸기가
// 모두 부르는데, 그 테스트들은 이것을 가짜로 바꿔서 한 번도 돌지 않았다. 틀리면 지운 클립의
// 영상이 서버에 남아 용량을 먹거나, 드라이브에 metadata.json만 남아 다음 당겨 오기가 클립을
// 되살린다.
//
// - 서버: 영상과 썸네일을 경로·주소로 지운다(없는 칸은 그대로 넘긴다)
// - 드라이브: 폴더 id가 있으면 **폴더 하나만** 지운다(안의 영상·썸네일·metadata.json이 함께)
// - 드라이브 폴더 id가 없으면(옛 클립) 영상·썸네일 파일을 하나씩, 빈 id는 건너뛴다
// - 모르는 제공자면 아무것도 안 지운다
//
// 실행: flutter test test/core/domain/collection_clip/delete_remote_link_source_test.dart
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/domain/collection_clip/data/datasources/clip_source_ref_datasource.dart';
import 'package:parrokit/core/infrastructure/services/cloud/google_drive_storage_service.dart';
import 'package:parrokit/core/infrastructure/services/cloud/user_file_storage.dart';
import 'package:parrokit/data/local/app_database.dart';

final _deleted = <String>[];

class _Storage implements UserFileStorage {
  @override
  Future<bool> deleteQuietly({String? path, String? url}) async {
    _deleted.add('r2 path=$path url=$url');
    return true;
  }

  @override
  Future<UploadedFile> uploadFile(File file,
          {required String path,
          String? contentType,
          void Function(int sent, int total)? onProgress}) =>
      throw UnimplementedError();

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
  Future<void> deleteFile(String fileId) async => _deleted.add('drive $fileId');
}

ClipSourceRef _ref(
  String provider, {
  String? storagePath,
  String? downloadUrl,
  String? thumbnailStoragePath,
  String? thumbnailDownloadUrl,
  String? cloudFolderId,
  String? remoteFileId,
  String? thumbnailRemoteFileId,
}) =>
    ClipSourceRef(
      clipId: 1,
      provider: provider,
      ownerScope: 'x',
      ownerKey: 'k',
      remoteDocId: 'd',
      storagePath: storagePath,
      downloadUrl: downloadUrl,
      thumbnailStoragePath: thumbnailStoragePath,
      thumbnailDownloadUrl: thumbnailDownloadUrl,
      cloudFolderId: cloudFolderId,
      remoteFileId: remoteFileId,
      thumbnailRemoteFileId: thumbnailRemoteFileId,
    );

void main() {
  late AppDatabase db;
  late ClipSourceRefDatasource refs;

  setUp(() {
    _deleted.clear();
    UserFileStorage.instance = _Storage();
    db = AppDatabase.withExecutor(NativeDatabase.memory());
    refs = ClipSourceRefDatasource(db, _Drive(), currentUid: () => 'u1');
  });
  tearDown(() => db.close());

  test('서버: 영상과 썸네일을 경로·주소로 지운다', () async {
    await refs.deleteRemoteLinkSource(_ref('server',
        storagePath: 'users/u1/clips/d/video.mp4',
        downloadUrl: 'https://r2/v',
        thumbnailStoragePath: 'users/u1/clips/d/thumbnail.jpg'));
    expect(_deleted, [
      'r2 path=users/u1/clips/d/video.mp4 url=https://r2/v',
      'r2 path=users/u1/clips/d/thumbnail.jpg url=null',
    ]);
  });

  test('드라이브: 폴더 id가 있으면 폴더 하나만 지운다', () async {
    await refs.deleteRemoteLinkSource(_ref('gdrive',
        cloudFolderId: 'folder-1',
        remoteFileId: 'video-1',
        thumbnailRemoteFileId: 'thumb-1'));
    expect(_deleted, ['drive folder-1']);
  });

  test('드라이브 폴더 id가 없으면 영상·썸네일 파일을 하나씩', () async {
    await refs.deleteRemoteLinkSource(_ref('gdrive',
        cloudFolderId: '',
        remoteFileId: 'video-1',
        thumbnailRemoteFileId: 'thumb-1'));
    expect(_deleted, ['drive video-1', 'drive thumb-1']);
  });

  test('드라이브의 빈 id는 건너뛴다', () async {
    await refs.deleteRemoteLinkSource(
        _ref('gdrive', remoteFileId: '', thumbnailRemoteFileId: 'thumb-1'));
    expect(_deleted, ['drive thumb-1']);
    _deleted.clear();
    await refs.deleteRemoteLinkSource(_ref('gdrive'));
    expect(_deleted, isEmpty);
  });

  test('모르는 제공자면 아무것도 안 지운다', () async {
    await refs.deleteRemoteLinkSource(_ref('dropbox',
        storagePath: 'p', cloudFolderId: 'f', remoteFileId: 'v'));
    expect(_deleted, isEmpty);
  });
}
