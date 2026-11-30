/**
 * 주인이 사라진 닉네임 선점을 뒤늦게 치운다(6차).
 *
 * `nicknames/{닉네임}` 문서가 있으면 그 닉네임은 쓸 수 없다
 * (`isNicknameAvailable`은 문서가 있는지만 본다). 그래서 문서가 남으면
 * **그 닉네임은 아무도 다시 쓸 수 없다. 본인이 다시 가입해도 못 쓴다.**
 *
 * 지금은 `deleteAccount`가 탈퇴할 때 선점을 푼다. 그래도 구멍이 둘 남는다.
 *
 * 1. **1.0.5로 탈퇴한 사람.** 그 판에는 `deleteAccount` 콜러블이 없었다.
 *    앱이 문서와 Auth 계정만 지웠으니 **닉네임만 남아 있다**
 * 2. **닉네임 바꾸기가 중간에 끊긴 경우.** 새 닉네임을 선점한 뒤 계정이
 *    사라지면 그 선점이 주인 없이 남는다
 *
 * **무엇을 '주인 없음'으로 보나 — `r2Orphans`와 같은 두 신호다.**
 * `users/{uid}` 문서가 없고 **그리고** Auth 계정도 없을 때만. 하나라도
 * 살아 있으면 건드리지 않는다. 되돌릴 수 없는 삭제라 **모르는 쪽은 전부
 * '건드리지 않는다'로 둔다.**
 *
 * 이름이 어긋난 선점(`users/{uid}.displayName`과 다른 닉네임)은 **일부러
 * 보지 않는다.** 앱은 Auth의 displayName을 먼저 믿으므로 Firestore 쪽이
 * 한 발 늦을 수 있고, 그걸 '버려진 것'으로 보면 **지금 쓰는 사람의
 * 닉네임을 빼앗는다.**
 */

import * as admin from "firebase-admin";
import {onSchedule} from "firebase-functions/v2/scheduler";
import {accountGone, AuthStore, DocStore} from "./r2Orphans";

/**
 * 한 번에 보는 닉네임 수. 넘으면 다음 차례로 넘긴다.
 *
 * 상한을 두는 이유는 **버그가 생겼을 때 번지는 범위**다. 하루 한 번이라
 * 급하지 않다.
 */
export const MAX_NICKNAMES_PER_RUN = 300;

/** 닉네임 문서 하나. uid는 무엇이 들어 있을지 모르므로 unknown으로 받는다. */
export type NicknameDoc = {nickname: string; uid: unknown};

/** 치워도 되는 닉네임과, 왜 그만큼만 봤는지. */
export type NicknameSweep = {
  orphans: string[];
  checked: number;
  skipped: number;
  left: number;
};

/**
 * 주인이 사라진 닉네임을 고른다. **고르기만 하고 지우지는 않는다.**
 *
 * uid가 빈 값이거나 글자가 아니면 건너뛴다 - 모르는 모양을 '주인 없음'으로
 * 보면 안 된다. 주인을 확인하다 터진 것도 건너뛴다.
 *
 * 같은 uid를 가리키는 닉네임이 여러 개일 수 있으므로 판단을 한 번만 하고
 * 기억한다.
 *
 * @param {DocStore} db Firestore
 * @param {AuthStore} auth Auth
 * @param {NicknameDoc[]} docs 볼 닉네임 문서들
 * @param {number} limit 한 번에 볼 수
 * @return {Promise<NicknameSweep>} 치워도 되는 닉네임과 센 수
 */
export async function orphanNicknames(
  db: DocStore,
  auth: AuthStore,
  docs: NicknameDoc[],
  limit: number = MAX_NICKNAMES_PER_RUN
): Promise<NicknameSweep> {
  const orphans: string[] = [];
  const decided = new Map<string, boolean>();
  let checked = 0;
  let skipped = 0;

  for (const doc of docs) {
    if (checked >= limit) break;
    checked++;

    const uid = doc.uid;
    if (typeof uid !== "string" || uid.length === 0) {
      // 누구 것인지 모르는 문서다. 지우면 산 사람의 이름이 날아갈 수 있다.
      skipped++;
      continue;
    }

    let gone = decided.get(uid);
    if (gone === undefined) {
      try {
        gone = await accountGone(db, auth, uid);
      } catch (error) {
        // 모르면 건드리지 않는다.
        skipped++;
        console.warn("[닉네임] 주인을 확인 못 했다", error);
        continue;
      }
      decided.set(uid, gone);
    }
    if (!gone) continue;

    orphans.push(doc.nickname);
  }

  return {orphans, checked, skipped, left: Math.max(0, docs.length - checked)};
}

export const cleanupOrphanNicknames = onSchedule(
  {
    // R2 주인 없는 파일 청소(04:30)가 끝난 뒤에 돈다.
    schedule: "every day 04:45",
    timeZone: "Asia/Seoul",
    memory: "512MiB",
    // 닉네임이 수천 개면 사람마다 두 번 읽는다. 기본 60초로는 모자란다.
    timeoutSeconds: 540,
  },
  async () => {
    const db = admin.firestore();
    const auth = admin.auth();

    const snapshot = await db.collection("nicknames").get();
    const docs: NicknameDoc[] = snapshot.docs.map((doc) => ({
      nickname: doc.id,
      uid: doc.get("uid"),
    }));

    const sweep = await orphanNicknames(db, auth, docs);

    let removed = 0;
    let failed = 0;
    for (const nickname of sweep.orphans) {
      try {
        await db.collection("nicknames").doc(nickname).delete();
        removed++;
      } catch (error) {
        failed++;
        console.warn("[닉네임] 선점을 못 치웠다", error);
      }
    }

    if (sweep.left > 0) {
      console.log(
        `[닉네임] orphan sweep: ${MAX_NICKNAMES_PER_RUN}개까지만 봤다. ` +
          `${sweep.left}개는 다음 차례`
      );
    }
    console.log(
      `[닉네임] orphan sweep: ${sweep.checked}개 봄, ` +
        `${removed}개 풀어 줌, ${failed}개 실패, ${sweep.skipped}개 건너뜀`
    );
  }
);
