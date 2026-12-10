// 차단한 사람의 댓글은 알리지 않는다(6차 반복 62).
//
// 차단하면 그 사람의 글과 댓글은 앱 화면에서 가려진다(앱의 `_blockedUserIds`).
// 그런데 알림은 그것을 몰라서, **차단한 사람이 내 글에 댓글을 달면 푸시가 그대로
// 왔다.** 가려 놓고 계속 울리면 차단이 반쪽이다. 애플 1.2도 괴롭히는 사람을 막는
// 수단을 요구한다.
//
// 읽는 쪽(Firestore)은 communityNotifications.ts에 있고, 여기에는 판단만 둔다.
// 그래야 Firebase 없이 시험할 수 있다.

/**
 * 받는 사람이 그 사람을 차단해 두었는지.
 *
 * @param {unknown} blockedUserIds 받는 사람 문서의 차단 목록. 없거나 이상할 수 있다.
 * @param {string} actorId 댓글을 쓴 사람.
 * @return {boolean} 차단해 두었으면 true.
 */
export function blocksActor(blockedUserIds: unknown, actorId: string): boolean {
  if (!actorId || !Array.isArray(blockedUserIds)) return false;
  return blockedUserIds.some((id) => id === actorId);
}
