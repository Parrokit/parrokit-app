// ============================================================================
// lib/core/collection_media/data/constants/clip_storage_constants.dart
// ============================================================================
//
// [역할]
// Clip 저장소 동기화 전반에서 공유하는 문자열 상수.
// 이 값들을 각 datasource/repository에서 따로 하드코딩하면 오탈자로 인한
// 가시성/동기화 버그가 재발하기 쉬우므로 반드시 이 상수를 통해서만 사용합니다.
//
// [레이어]
// Core > Collection Media > Data > Constants
// ============================================================================

import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:parrokit/core/shared/utils/operator_access.dart';

class ClipStorageConstants {
  ClipStorageConstants._();

  static const String ownerScopeDevice = 'device';
  static const String ownerScopeAppAccount = 'app_account';
  static const String ownerScopeCloudAccount = 'cloud_account';

  static const String providerServer = 'server';
  static const String providerGoogleDrive = 'gdrive';

  static const String storageModeLocal = 'local';
  static const String storageModeServer = 'server';
  static const String storageModeGoogleDrive = 'gdrive';

  /// 클립을 둘 수 있는 자리 전부(정리 잡 반복 328).
  ///
  /// 전에는 보관함 화면(받은 자리가 아는 자리인지)과 클립 만들기(폴더 이름
  /// 모으기)가 저마다 셋을 늘어놓았다. 자리가 늘 때 한 곳만 고치면 그 자리로
  /// 가라는 주소가 조용히 기기 탭으로 열리거나, 그 자리의 폴더가 고르기 창에
  /// 안 뜬다.
  static const List<String> allStorageModes = [
    storageModeLocal,
    storageModeServer,
    storageModeGoogleDrive,
  ];

  /// 서버 메타 문서에 적는 **이 기기 클립의 id** 칸(정리 잡 반복 160).
  ///
  /// 쓰는 쪽이 둘이고(클라우드 메타 저장, 서버로 옮기기) 읽는 쪽이 하나다
  /// (`cleanupLegacyLibraryClipDocs`가 이 칸으로 **같은 클립의 옛 메타 문서**를
  /// 찾아 지운다). 이름이 어긋나면 옛 문서를 못 찾아 같은 클립의 메타가
  /// 겹겹이 쌓인다 - 복원할 때 같은 클립이 여러 번 나온다.
  static const String localIdField = 'localId';

  /// 서버 스토리지 유료화 준비 중 — 결제 연동 전까지 UI에서 잠가둔다.
  /// 결제가 붙으면 이 값을 false로 바꾼다.
  static const bool isServerStorageLocked = true;

  /// 구독한 사람인지. SubscriptionProvider가 티어를 읽을 때마다 갱신한다.
  ///
  /// 구독 화면은 '서버 백업 5GB·30GB'를 혜택으로 내걸었는데, 이 잠금이
  /// 티어를 보지 않아서 **구독해도 서버에 둔 클립을 불러오지도 못했다**
  /// (5차 457). 실제로 한도를 막는 것은 서버(checkStorageQuota)이고,
  /// 앱은 보여 줄지 말지만 정한다.
  static bool isSubscriber = false;

  /// 현재 로그인된 계정 기준으로 서버 스토리지가 실제로 잠겨있는지 여부.
  /// 운영자 계정은 유료화 전에도 테스트/디버깅을 위해 예외로 둔다. 서버
  /// 탭/전환 시트 등 잠금이 필요한 모든 곳이 이 메서드 하나만 참조하도록
  /// 통일한다.
  static bool isServerStorageLockedForCurrentUser() {
    if (!isServerStorageLocked) return false;
    if (isSubscriber) return false;
    return !isOperatorUid(currentUid());
  }

  /// 지금 로그인한 계정의 uid를 읽는 길. 기본은 Firebase다(지금 동작).
  ///
  /// 전에는 위에서 `FirebaseAuth.instance`를 바로 읽어서 '운영자면 열고,
  /// 아니면 잠근다' 갈래를 테스트로 볼 수 없었다(정리 잡 반복 415).
  @visibleForTesting
  static String? Function() currentUid = _firebaseUid;

  static String? _firebaseUid() => fb.FirebaseAuth.instance.currentUser?.uid;
}
