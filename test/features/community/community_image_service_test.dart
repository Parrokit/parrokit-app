// 커뮤니티 글 사진 올리기·지우기의 실제 길(정리 잡 반복 542).
//
// 글 쓰기 테스트들은 이 서비스를 가짜로 둔다. 그래서 11줄 중 7줄이 안 돌았다.
// 저장소(UserFileStorage)를 가짜로 바꿔 끼워 본다:
// - 사진은 내 폴더의 그 글 아래(users/<나>/posts/<글>/<시각>.jpg)에
//   image/jpeg로 올리고 받은 주소를 돌려준다
// - 진행은 0~1로 바꿔 알린다(전체가 0이면 0 - 0으로 나누지 않는다)
// - 올리다 터지면 던지지 않고 null(그 사진만 빼고 글을 올린다)
// - 지우기는 여러 장을 한꺼번에, 조용히(실패해도 던지지 않는다)
//
// 실행: flutter test test/features/community/community_image_service_test.dart
import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/infrastructure/services/cloud/user_file_storage.dart';
import 'package:parrokit/features/community/shell/data/services/community_image_service.dart';

class _Storage implements UserFileStorage {
  final uploads = <(String path, String? type)>[];
  final deleted = <String>[];
  bool uploadFails = false;
  bool deleteFails = false;
  List<(int, int)> progress = [];

  /// 채워 두면 지우기가 이것이 끝날 때까지 돈다(한꺼번에 보내는지 본다).
  Completer<void>? deleteGate;

  @override
  Future<UploadedFile> uploadFile(File file,
      {required String path,
      String? contentType,
      void Function(int sent, int total)? onProgress}) async {
    uploads.add((path, contentType));
    for (final (sent, total) in progress) {
      onProgress?.call(sent, total);
    }
    if (uploadFails) throw const UserFileStorageException('막힘');
    return UploadedFile(path: path, url: 'https://cdn/$path', size: 1);
  }

  @override
  Future<bool> deleteQuietly({String? path, String? url}) async {
    deleted.add(url!);
    await deleteGate?.future;
    return !deleteFails;
  }

  @override
  Future<UploadedFile> uploadBytes(Uint8List bytes,
          {required String path,
          String? contentType,
          void Function(int sent, int total)? onProgress}) =>
      throw UnimplementedError();

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

void main() {
  late _Storage storage;
  late Directory dir;
  late File photo;
  final service = CommunityImageService();

  setUp(() async {
    storage = _Storage();
    UserFileStorage.instance = storage;
    dir = await Directory.systemTemp.createTemp('community_image');
    photo = File('${dir.path}/p.jpg')..writeAsBytesSync([1, 2, 3]);
  });
  tearDown(() => dir.delete(recursive: true));

  test('내 폴더의 그 글 아래에 jpeg로 올리고 받은 주소를 돌려준다', () async {
    final url =
        await service.uploadImageToStorage(photo, userId: 'u1', postId: 'p9');
    final (path, type) = storage.uploads.single;
    expect(path, matches(RegExp(r'^users/u1/posts/p9/\d+\.jpg$')));
    expect(type, 'image/jpeg');
    expect(url, 'https://cdn/$path');
  });

  test('진행은 0~1로 바꿔 알리고, 전체가 0이면 0', () async {
    storage.progress = [(0, 0), (25, 100), (100, 100)];
    final seen = <double>[];
    await service.uploadImageToStorage(photo,
        userId: 'u1', postId: 'p9', onProgress: seen.add);
    expect(seen, [0.0, 0.25, 1.0]);
  });

  test('올리다 터지면 던지지 않고 null', () async {
    storage.uploadFails = true;
    expect(
        await service.uploadImageToStorage(photo, userId: 'u1', postId: 'p9'),
        isNull);
  });

  test('여러 장을 한꺼번에 조용히 지운다(실패해도 던지지 않는다)', () async {
    storage
      ..deleteFails = true
      ..deleteGate = Completer();
    final done = service.deleteImagesQuietly(['https://a', 'https://b']);
    await pumpEventQueue();
    expect(storage.deleted, ['https://a', 'https://b'],
        reason: '첫 장이 끝나기 전에 둘째 장도 보낸다');
    storage.deleteGate!.complete();
    await done;
  });

  test('한 장 지우기는 저장소의 답을 그대로 돌려준다', () async {
    expect(await service.deleteImageFromStorage('https://a'), isTrue);
    storage.deleteFails = true;
    expect(await service.deleteImageFromStorage('https://b'), isFalse);
  });
}
