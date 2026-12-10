// 로그인한 사람의 정보를 한 사람으로 합치는 규칙(5차 385).
//
// 정보는 세 곳에서 온다. Firebase 인증(이름·메일·사진), 서버 문서(패롯·
// 크래커·안 읽은 알림·차단 목록), 기기에 적어 둔 캐시(서버에 못 닿을 때).
// 전에는 이 합치는 코드가 로그인 길마다 하나씩, 일곱 벌로 있었다. 그중
// 여섯 벌은 `lastNicknameChangedAt`을 빠뜨려서, 그 길로 로그인하면 닉네임을
// 바꾼 날짜가 사라지고 30일 제한이 풀린 것처럼 보였다.

import 'package:parrokit/data/models/user.dart';

/// 인증·서버·기기 정보를 하나로 합친다.
///
/// 고르는 차례는 늘 같다: 인증 → 서버 → 기기. 숫자는 없으면 0.
///
/// 기기 캐시는 [uid]의 것일 때만 쓴다. 다른 계정 것이면 없는 것으로 본다.
AppUser mergeAppUser({
  required String uid,
  String? authDisplayName,
  String? authEmail,
  String? authPhotoUrl,
  AppUser? server,
  AppUser? local,

  /// 만든 날짜가 어디에도 없을 때 지금으로 둘지. 회원가입 길에서 쓴다.
  bool createdAtDefaultsToNow = false,

  /// 메일이 어디에도 없을 때 빈 글로 둘지(null 대신).
  bool emailDefaultsToEmpty = false,
  DateTime? now,
}) {
  final at = now ?? DateTime.now();
  // 기기 캐시가 **다른 계정 것이면 쓰지 않는다**(6차 반복 49).
  //
  // 캐시는 계정별로 나뉘어 있지 않다(`UserPrefs`가 `user.*` 한 벌만 쓴다).
  // 로그아웃이 그 칸들을 지우지만, 지우기 전에 앱이 죽으면 남는다. 그 뒤 다른
  // 계정으로 들어왔는데 서버 문서를 못 읽으면(시간 초과·오프라인, `user_repository`가
  // `catch`로 삼키고 `server = null`로 둔다) 아래 `??`가 전 사람의 캐시로 떨어졌다.
  // 그러면 **전 사람의 패롯·크래커·차단 목록이 이 사람 화면에 뜨고**, 곧 이어지는
  // `saveUser`가 그 값을 이 사람 것으로 적어 버린다.
  //
  // 이름·메일·사진은 인증 정보가 먼저라 가려졌지만, 숫자와 차단 목록은 서버와
  // 기기뿐이라 그대로 새어 나왔다.
  final cached =
      local == null || (local.id.isNotEmpty && local.id != uid) ? null : local;
  final email = authEmail ?? server?.email ?? cached?.email;
  return AppUser(
    id: uid,
    displayName: authDisplayName ?? server?.displayName ?? cached?.displayName,
    email: email ?? (emailDefaultsToEmpty ? '' : null),
    photoUrl: authPhotoUrl ?? server?.photoUrl ?? cached?.photoUrl,
    parrots: server?.parrots ?? cached?.parrots ?? 0,
    subParrots: server?.subParrots ?? cached?.subParrots ?? 0,
    crackers: server?.crackers ?? cached?.crackers ?? 0,
    unreadNotificationCount:
        server?.unreadNotificationCount ?? cached?.unreadNotificationCount ?? 0,
    blockedUserIds:
        server?.blockedUserIds ?? cached?.blockedUserIds ?? const [],
    createdAt: server?.createdAt ??
        cached?.createdAt ??
        (createdAtDefaultsToNow ? at : null),
    updatedAt: at,
    // 닉네임을 바꾼 날짜는 30일 제한의 근거다. 어느 길로 로그인해도 지킨다.
    lastNicknameChangedAt:
        server?.lastNicknameChangedAt ?? cached?.lastNicknameChangedAt,
  );
}
