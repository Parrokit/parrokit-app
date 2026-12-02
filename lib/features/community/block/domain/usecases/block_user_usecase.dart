import 'package:parrokit/features/community/block/domain/repositories/block_repository.dart';

class BlockUserUseCase {
  final BlockRepository _repository;

  BlockUserUseCase(this._repository);

  Future<String?> executeByDisplayName({
    required String uid,
    required List<String> blockedUserIds,
    required String displayName,
  }) async {
    final blockedUserId =
        await _repository.resolveUserIdByDisplayName(displayName);
    return _blockResolved(
      uid: uid,
      blockedUserIds: blockedUserIds,
      resolvedUserId: blockedUserId,
    );
  }

  Future<String?> executeByUid({
    required String uid,
    required List<String> blockedUserIds,
    required String blockedUserId,
  }) async {
    final resolvedUserId = await _repository.resolveUserIdByUid(blockedUserId);
    return _blockResolved(
      uid: uid,
      blockedUserIds: blockedUserIds,
      resolvedUserId: resolvedUserId,
    );
  }

  /// 찾은 사람을 차단한다. 못 찾았으면 null, 나 자신이면 던진다, 이미
  /// 막았으면 서버에 또 쓰지 않는다.
  ///
  /// 전에는 닉네임·uid 두 갈래가 이 꼬리를 글자까지 같게 따로 적었다(정리
  /// 잡 반복 294). 한쪽만 '이미 막았으면 건너뛰기'를 빠뜨리면 그 길로만
  /// 서버에 같은 차단이 또 쓰인다. 나 자신일 때 던지는 말은 화면이 그대로
  /// 띄운다(`userErrorMessage`). 말투 가드가 `throw Exception('…')` 꼴로
  /// 세므로 상수로 빼지 않고 여기 한 곳에 둔다.
  Future<String?> _blockResolved({
    required String uid,
    required List<String> blockedUserIds,
    required String? resolvedUserId,
  }) async {
    if (resolvedUserId == null || resolvedUserId.isEmpty) {
      return null;
    }

    if (resolvedUserId == uid) {
      throw Exception('자기 자신은 차단할 수 없습니다.');
    }

    if (!blockedUserIds.contains(resolvedUserId)) {
      await _repository.blockUser(uid: uid, blockedUserId: resolvedUserId);
    }

    return resolvedUserId;
  }
}
