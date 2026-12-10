// ============================================================================
// lib/core/collection_media/domain/repositories/collection_repository.dart
// ============================================================================
//
// [역할]
// Collection 조회(가시성 필터 포함)를 위한 추상 계약(Repository 인터페이스).
//
// [레이어]
// Core > Collection Media > Domain > Repositories
// ============================================================================

import 'package:parrokit/data/local/app_database.dart';

/// '모든 폴더'를 고른 상태의 그룹 id. `null`(어느 그룹에도 없는 콜렉션)과
/// 다르다.
///
/// 저장소·ClipProvider·폴더 화면이 `-1`을 아홉 자리에 손으로 적고 있었다
/// (정리 잡 반복 295). 한 자리만 바뀌면 '모든 폴더'를 눌러도 빈 목록이 뜨거나
/// 경로 줄이 '모든 폴더' 대신 그룹 이름을 찾다 비게 된다.
const int allGroupsId = -1;

/// '모든 클립'(또는 '그룹 내 모든 클립')을 고른 상태의 콜렉션 id. 실제
/// 콜렉션이 아니라 지금 범위의 클립을 합쳐 보이는 가상 뷰다. `null`(콜렉션에
/// 없는 클립)과 다르다.
///
/// ClipProvider·클립 지우기·폴더 화면이 `-1`을 여섯 자리에 손으로 적고
/// 있었다(정리 잡 반복 296). 한 자리만 바뀌면 클립을 지운 뒤 '모든 클립'이
/// 없는 콜렉션으로 셈해져 목록이 빈다.
const int allClipsCollectionId = -1;

abstract class CollectionRepository {
  Future<List<Collection>> getVisibleCollectionsForGroup(
    int? groupId,
    String storageMode,
  );

  Future<List<Collection>> getAllVisibleCollections(String storageMode);
}
