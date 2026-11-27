// Google Drive로 옮기다 엎어지면 이번에 만든 폴더를 되돌리는지 지킨다.
//
// 서버(R2) 쪽에는 같은 되돌리기가 있었다(5차 510, server_upload_rollback_test).
// Drive 쪽에는 없었다. 영상은 올라갔는데 metadata나 DB 쓰기에서 실패하면
// 아무도 가리키지 않는 폴더가 Drive에 남는데, 그 폴더에는 metadata.json이
// 들어 있어 **다음 클라우드 pull이 그것을 딴 클립으로 주워 온다**(중복).
// 다시 눌러 볼 때마다 새 remoteDocId로 또 하나씩 쌓인다.
//
// moveClipToGoogleDrive는 Drift DB와 Drive 계정이 다 있어야 돌아서 통째로
// 부르는 테스트를 두기 어렵다. 서버 쪽과 같이 되돌리기가 사라지지 않았는지만 본다.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final source = File(
    'lib/core/domain/collection_clip/data/repositories/'
    'clip_migration_repository_impl.dart',
  ).readAsStringSync();

  /// Drive로 옮기는 토막만. 성공 로그 뒤의 catch 갈래까지 들어가야 하므로
  /// 다음 메서드(moveClipToLocal) 앞까지 자른다.
  final driveUpload = source.substring(
    source.indexOf('move-to-gdrive start'),
    source.indexOf('Future<void> moveClipToLocal'),
  );

  test('올린 폴더 id를 적어 둔다', () {
    expect(driveUpload.contains('uploadedFolderId = result.folderId'), isTrue);
  });

  test('실패하면 올린 폴더를 지운다', () {
    final calls =
        '_discardUploadedDriveFolder(uploadedFolderId'.allMatches(driveUpload);
    // FirebaseException 갈래와 나머지 갈래 두 곳 모두에 있어야 한다.
    expect(calls.length, 2);
  });

  // Dart의 Error는 Exception이 아니다(5차 563). 'on Exception'으로만 받으면
  // StateError·TypeError가 났을 때 되돌리기를 건너뛴다. 이 블록 안에는
  // StateError를 던지는 자리와 Drive·Firestore 값을 다루는 자리가 있다.
  test('Error도 받아서 되돌린다', () {
    expect(driveUpload.contains('} on Exception catch'), isFalse,
        reason: 'Exception만 받으면 Error에서 새어 나간다');
    expect(driveUpload.contains('} catch (e, st) {'), isTrue);
  });

  // 파일을 하나씩 지우면 중간에 실패한 호출 탓에 metadata.json만 남은 폴더가
  // 생기고, pull sync가 그것을 딴 클립으로 주워 온다
  // (clip_source_ref_datasource.dart가 같은 까닭으로 폴더를 지운다).
  test('폴더를 통째로 지운다', () {
    final helper = source.substring(
      source.indexOf('Future<void> _discardUploadedDriveFolder'),
    );
    expect(helper.contains('googleDriveStorageService.deleteFile(folderId)'),
        isTrue);
  });

  // 지우다 또 실패해도 원래 오류를 덮으면 까닭을 알 수 없다.
  test('되돌리기가 실패해도 원래 오류를 덮지 않는다', () {
    final helper = source.substring(
      source.indexOf('Future<void> _discardUploadedDriveFolder'),
      source.indexOf('Future<void> moveClipToGoogleDrive'),
    );
    expect(helper.contains('rethrow'), isFalse);
    expect(helper.contains('AppLogger.w('), isTrue);
  });
}
