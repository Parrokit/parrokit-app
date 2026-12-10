// 주인이 사라진 닉네임 선점을 치운다(6차).
//
// 되돌릴 수 없는 삭제라, '모르는 때'가 전부 '건드리지 않는다'로 가는지를 본다.
// 산 사람의 이름을 빼앗으면 그 사람은 다시 쓸 수 없다.
//
// 실행: functions에서 `npm run test:nicknames`
import {test} from "node:test";
import assert from "node:assert/strict";
import {createRequire} from "node:module";
import {readFileSync} from "node:fs";

const require = createRequire(import.meta.url);
const {orphanNicknames, MAX_NICKNAMES_PER_RUN} =
  require("../lib/nicknameOrphans.js");

const source = readFileSync("src/nicknameOrphans.ts", "utf8");

// uid별로 문서 존재 여부를 끼운다.
const storeOf = (userDocs) => ({
  collection: () => ({
    doc: (uid) => ({get: async () => ({exists: userDocs.has(uid)})}),
  }),
});
const authOf = (liveUids) => ({
  getUser: async (uid) => {
    if (liveUids.has(uid)) return {uid};
    const error = new Error("no user");
    error.code = "auth/user-not-found";
    throw error;
  },
});

const docs = (...pairs) =>
  pairs.map(([nickname, uid]) => ({nickname, uid}));

// --- 누구 것을 치워도 되나 ---

test("문서도 Auth도 없으면 치운다", async () => {
  const sweep = await orphanNicknames(
    storeOf(new Set()),
    authOf(new Set()),
    docs(["버려진이름", "gone"])
  );
  assert.deepEqual(sweep.orphans, ["버려진이름"]);
  assert.equal(sweep.checked, 1);
  assert.equal(sweep.skipped, 0);
});

test("문서가 살아 있으면 건드리지 않는다", async () => {
  const sweep = await orphanNicknames(
    storeOf(new Set(["live"])),
    authOf(new Set()),
    docs(["쓰는이름", "live"])
  );
  assert.deepEqual(sweep.orphans, []);
});

test("Auth 계정이 살아 있으면 건드리지 않는다", async () => {
  const sweep = await orphanNicknames(
    storeOf(new Set()),
    authOf(new Set(["live"])),
    docs(["쓰는이름", "live"])
  );
  assert.deepEqual(sweep.orphans, []);
});

// uid가 없는 문서를 '주인 없음'으로 보면, 모양만 다른 산 사람의 선점이
// 날아간다.
test("uid가 없거나 글자가 아니면 건너뛴다", async () => {
  const sweep = await orphanNicknames(
    storeOf(new Set()),
    authOf(new Set()),
    docs(["빈값", ""], ["없음", undefined], ["숫자", 7], ["널", null])
  );
  assert.deepEqual(sweep.orphans, []);
  assert.equal(sweep.skipped, 4);
});

// 권한·네트워크 오류를 '없다'로 보면 산 사람의 이름이 날아간다.
test("주인을 확인 못 하면 건너뛴다", async () => {
  const auth = {
    getUser: async () => {
      const error = new Error("권한 없음");
      error.code = "auth/insufficient-permission";
      throw error;
    },
  };
  const sweep = await orphanNicknames(
    storeOf(new Set()),
    auth,
    docs(["이름", "unknown"])
  );
  assert.deepEqual(sweep.orphans, []);
  assert.equal(sweep.skipped, 1);
});

test("문서 읽기가 터져도 건너뛴다", async () => {
  const db = {
    collection: () => ({
      doc: () => ({
        get: async () => {
          throw new Error("읽기 실패");
        },
      }),
    }),
  };
  const sweep = await orphanNicknames(
    db,
    authOf(new Set()),
    docs(["이름", "unknown"])
  );
  assert.deepEqual(sweep.orphans, []);
  assert.equal(sweep.skipped, 1);
});

// 하나가 터져도 나머지는 본다. 전체를 접으면 영영 안 치워진다.
test("한 명을 확인 못 해도 나머지는 본다", async () => {
  let calls = 0;
  const auth = {
    getUser: async (uid) => {
      calls++;
      if (uid === "boom") throw new Error("터짐");
      const error = new Error("no user");
      error.code = "auth/user-not-found";
      throw error;
    },
  };
  const sweep = await orphanNicknames(
    storeOf(new Set()),
    auth,
    docs(["터진것", "boom"], ["버려진것", "gone"])
  );
  assert.deepEqual(sweep.orphans, ["버려진것"]);
  assert.equal(sweep.skipped, 1);
  assert.equal(calls, 2);
});

// 닉네임 바꾸기가 끊기면 한 uid에 선점이 둘 남는다. 주인이 사라졌으면
// 둘 다 풀어 줘야 한다.
test("한 사람의 선점이 여럿이면 다 풀어 준다", async () => {
  const sweep = await orphanNicknames(
    storeOf(new Set()),
    authOf(new Set()),
    docs(["옛이름", "gone"], ["새이름", "gone"])
  );
  assert.deepEqual(sweep.orphans, ["옛이름", "새이름"]);
});

// 같은 사람을 두 번 읽으면 읽기 수가 배로 든다.
test("같은 uid는 한 번만 확인한다", async () => {
  let reads = 0;
  const db = {
    collection: () => ({
      doc: () => ({
        get: async () => {
          reads++;
          return {exists: false};
        },
      }),
    }),
  };
  await orphanNicknames(
    db,
    authOf(new Set()),
    docs(["하나", "gone"], ["둘", "gone"], ["셋", "gone"])
  );
  assert.equal(reads, 1);
});

// --- 한 번에 보는 수 ---

test("상한을 넘으면 남은 수를 알려 준다", async () => {
  const sweep = await orphanNicknames(
    storeOf(new Set()),
    authOf(new Set()),
    docs(["하나", "a"], ["둘", "b"], ["셋", "c"]),
    2
  );
  assert.equal(sweep.checked, 2);
  assert.equal(sweep.left, 1);
  assert.deepEqual(sweep.orphans, ["하나", "둘"]);
});

test("한 번에 보는 수에 상한이 있다", () => {
  assert.ok(MAX_NICKNAMES_PER_RUN > 0 && MAX_NICKNAMES_PER_RUN <= 1000);
});

// --- 함수가 그 판단을 실제로 지키나 ---

const stripComments = (text) =>
  text
    .split("\n")
    .filter((line) => !/^\s*(\/\/|\*|\/\*)/.test(line))
    .join("\n");

test("고른 것만 지운다", () => {
  const code = stripComments(source);
  // 지우기는 orphanNicknames가 고른 목록만 돈다.
  assert.match(code, /for \(const nickname of sweep\.orphans\)/);
  const at = code.indexOf("const sweep = await orphanNicknames(");
  const deleteAt = code.indexOf(".delete()");
  assert.ok(at > 0 && deleteAt > at, "지우기가 고르기보다 앞에 있다");
  // 선점 문서만 지운다. 사람 문서나 다른 컬렉션은 건드리지 않는다.
  const deleteLine = code.slice(code.lastIndexOf("db.collection", deleteAt),
    deleteAt);
  assert.match(deleteLine, /nicknames/);
});

// 이름이 어긋난 선점은 일부러 보지 않는다. Auth의 displayName이 앞서므로
// Firestore 쪽이 늦으면 지금 쓰는 이름을 빼앗는다.
test("displayName과 맞춰 보지 않는다", () => {
  const code = stripComments(source);
  assert.ok(
    !/displayName/.test(code),
    "이름을 맞춰 보면 지금 쓰는 사람의 닉네임을 빼앗을 수 있다"
  );
});

test("탈퇴 쪽과 같은 '주인 없음' 판단을 쓴다", () => {
  const code = stripComments(source);
  assert.match(code, /accountGone\(db, auth, uid\)/);
  assert.match(code, /from "\.\/r2Orphans"/);
});

test("R2 청소와 겹치지 않는 시간에 넉넉히 돈다", () => {
  assert.match(source, /schedule: "every day 04:45"/);
  assert.match(source, /timeZone: "Asia\/Seoul"/);
  assert.match(source, /timeoutSeconds: 540/);
});
