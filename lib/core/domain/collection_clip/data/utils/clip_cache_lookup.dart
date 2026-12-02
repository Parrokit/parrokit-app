import 'package:drift/drift.dart';

import 'package:parrokit/core/domain/collection_clip/data/constants/clip_storage_constants.dart';
import 'package:parrokit/data/local/app_database.dart';

// 받아 둔 클립 파일(캐시) 한 줄을 찾는 조회(정리 잡 반복 336).
//
// '클립·제공자·주인 범위·주인 열쇠 넷이 모두 맞는 한 줄'을 찾는 같은 조회가
// 세 곳에 있었다 - 원본 정보 datasource, 보관함 Provider, 쇼츠. 조건 하나만
// 빠져도 다른 계정이 받아 둔 파일을 내 것으로 읽는다.

/// [clipId]·[provider]·[ownerScope]·[ownerKey]가 모두 맞는 캐시 한 줄.
Future<ClipCacheEntry?> findClipCacheEntry(
  AppDatabase db, {
  required int clipId,
  required String provider,
  required String ownerScope,
  required String ownerKey,
}) {
  return (db.select(db.clipCacheEntries)
        ..where(
          (c) =>
              c.clipId.equals(clipId) &
              c.provider.equals(provider) &
              c.ownerScope.equals(ownerScope) &
              c.ownerKey.equals(ownerKey),
        )
        ..limit(1))
      .getSingleOrNull();
}

/// 앱 계정 [accountId]로 [clip]의 캐시를 찾는다. 보관함 목록과 쇼츠가 쓴다.
///
/// 저장 방식 글자를 그대로 제공자로 쓰고(`server`·`gdrive`), 주인 범위는
/// Drive면 `cloud_account`, 아니면 `app_account`로 본다.
///
/// 주인 열쇠로 **앱 계정 id**를 쓴다는 점이 원본 정보 datasource와 다르다
/// (거기는 Drive 클립이면 Google 계정 열쇠로 묻는다). 전부터 그랬고, 여기서는
/// 그대로 옮겼다.
Future<ClipCacheEntry?> clipCacheEntryForAccount(
  AppDatabase db,
  Clip clip,
  String accountId,
) {
  // gdrive 클립의 캐시 엔트리는 ownerScope='cloud_account'로 저장되므로
  // storageMode에 맞춰 분기해야 한다. (server -> app_account)
  final ownerScope =
      clip.storageMode == ClipStorageConstants.storageModeGoogleDrive
          ? ClipStorageConstants.ownerScopeCloudAccount
          : ClipStorageConstants.ownerScopeAppAccount;
  return findClipCacheEntry(
    db,
    clipId: clip.id,
    provider: clip.storageMode,
    ownerScope: ownerScope,
    ownerKey: accountId,
  );
}
