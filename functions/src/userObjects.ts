// 한 사람 몫의 R2 객체가 어디에 있는지 — **한 군데에만** 적어 둔다.
//
// 탈퇴할 때 지우는 쪽(accountDelete)과 뒤늦게 고아를 치우는 쪽(r2Orphans)이
// 같은 목록을 봐야 한다. 두 벌이 되면 한쪽만 고쳐 조용히 어긋난다.
//
// 이 파일은 프로젝트 안 다른 모듈을 가져오지 않는다. 순수 함수뿐이다.

/**
 * 탈퇴한 사람의 R2 파일 접두사(6차 반복 67).
 *
 * R2 공개 주소는 영구적이라(pub-….r2.dev) 문서를 지워도 주소를 아는 사람은
 * 영상·음성을 계속 받을 수 있다. 탈퇴 창은 "모든 데이터가 지워진다"고
 * 말하고, 애플 5.1.1(v)도 계정 삭제가 데이터를 실제로 지울 것을 요구한다.
 *
 * 공개 글 사진(`users/{uid}/posts/`)과 프로필 사진(`users/{uid}/profile_*`)은
 * **여기 없다.** 남아 있는 글이 그 주소를 그대로 박아 두고 있어
 * (`post.authorAvatarUrl`, 글 본문 사진) 지우면 남의 화면에서 사진이 깨진다.
 * 그건 따로 결정할 일로 남겼다(6차 안건).
 *
 * @param {string} uid 그 사람
 * @return {string[]} 접두사 목록
 */
export function userObjectPrefixes(uid: string): string[] {
  return [
    `users/${uid}/clips/`,
    `users/${uid}/content-studio/`,
    `caption-inputs/${uid}/`,
  ];
}

/**
 * 객체 키에서 사람을 읽는다. 우리 모양이 아니면 null.
 *
 * @param {string} key 객체 키
 * @return {string | null} uid
 */
export function uidOfKey(key: string): string | null {
  const parts = key.split("/");
  if (parts.length < 3) return null;
  if (parts[0] !== "users" && parts[0] !== "caption-inputs") return null;
  return parts[1] || null;
}

/**
 * 치울 수 있는 객체를 사람별로 묶는다(6차 반복 68).
 *
 * [userObjectPrefixes] 아래 있는 것만 담는다. 글 사진·프로필 사진은
 * 애초에 담기지 않으므로, 이걸 쓰는 쪽은 그것들을 지울 수 없다.
 *
 * @param {string[]} keys 버킷에서 나열한 키
 * @return {Map<string, string[]>} uid별 지울 수 있는 키
 */
export function sweepTargets(keys: string[]): Map<string, string[]> {
  const out = new Map<string, string[]>();
  for (const key of keys) {
    const uid = uidOfKey(key);
    if (!uid) continue;
    if (!userObjectPrefixes(uid).some((prefix) => key.startsWith(prefix))) {
      continue;
    }
    const list = out.get(uid) ?? [];
    list.push(key);
    out.set(uid, list);
  }
  return out;
}
