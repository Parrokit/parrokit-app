// 탈퇴하면 R2 파일도 지운다(6차).
//
// R2 공개 주소는 영구적이다(pub-….r2.dev). 전에는 Firestore 문서와 Auth
// 계정만 지워서, 주소를 아는 사람은 탈퇴한 사람의 영상·음성을 계속 받을
// 수 있었다. 탈퇴 창은 "모든 데이터가 지워진다"고 말한다.
//
// 실행: functions에서 `npm run test:accountdelete`
import {test} from "node:test";
import assert from "node:assert/strict";
import {createRequire} from "node:module";
import {readFileSync} from "node:fs";

const require = createRequire(import.meta.url);
const {userObjectPrefixes} = require("../lib/accountDelete.js");

const source = readFileSync("src/accountDelete.ts", "utf8");

test("클립·생성 영상·자막 원본을 모두 집는다", () => {
  const prefixes = userObjectPrefixes("uid-1");
  assert.ok(prefixes.includes("users/uid-1/clips/"));
  assert.ok(prefixes.includes("users/uid-1/content-studio/"));
  assert.ok(prefixes.includes("caption-inputs/uid-1/"));
});

// 접두사가 전부 /로 끝나야 한다. `users/uid-1/clip`처럼 끝나면 다른
// 사람의 uid가 걸리지는 않지만, 뜻하지 않은 폴더까지 긁는다.
test("접두사는 슬래시로 끝난다", () => {
  for (const prefix of userObjectPrefixes("uid-1")) {
    assert.ok(prefix.endsWith("/"), `${prefix}가 /로 끝나지 않는다`);
    assert.ok(prefix.includes("uid-1"), `${prefix}에 uid가 없다`);
  }
});

// 남이 쓰는 파일을 지우지 않는다.
//
// users/{uid}/ 를 통째로 지우면 공개 글 사진(posts/)과 프로필 사진
// (profile_*)까지 사라진다. 남아 있는 글이 그 주소를 박아 두고 있어서
// (post.authorAvatarUrl) 남의 화면에서 사진이 깨진다. 그 결정은 따로 한다.
test("공개 글·프로필 사진은 건드리지 않는다", () => {
  const prefixes = userObjectPrefixes("uid-1");
  assert.ok(
    !prefixes.includes("users/uid-1/"),
    "users/{uid}/ 를 통째로 지우면 남아 있는 글의 사진이 깨진다"
  );
  for (const prefix of prefixes) {
    assert.ok(!prefix.includes("/posts/"), `${prefix}가 글 사진을 집는다`);
    assert.ok(!prefix.includes("profile"), `${prefix}가 프로필 사진을 집는다`);
  }
});

test("uid가 섞이지 않는다", () => {
  for (const prefix of userObjectPrefixes("uid-1")) {
    assert.ok(!prefix.includes("uid-2"));
  }
  assert.notDeepEqual(
    userObjectPrefixes("uid-1"),
    userObjectPrefixes("uid-2")
  );
});

// 순서가 핵심이다. Auth 계정을 지우면 앱이 다시 부를 수 없으므로, 파일을
// 그 앞에서 지워야 한다. 뒤에 두면 중간에 끊겼을 때 파일을 치울 주인이
// 사라진다.
test("파일을 Auth 계정보다 먼저 지운다", () => {
  const r2At = source.indexOf("r2DeletePrefix(prefix)");
  const authAt = source.indexOf("admin.auth().deleteUser(uid)");
  assert.ok(r2At > 0, "R2 삭제가 없다");
  assert.ok(authAt > 0, "Auth 삭제가 없다");
  assert.ok(r2At < authAt, "R2 삭제가 Auth 삭제보다 뒤에 있다");
});

// R2 설정이 어긋나 있는 동안 아무도 탈퇴할 수 없게 되면 지금보다 나쁘다.
// 그래서 파일 삭제가 터져도 탈퇴는 끝낸다.
test("파일 삭제가 터져도 탈퇴는 끝낸다", () => {
  const start = source.indexOf("for (const prefix of userObjectPrefixes(uid))");
  const end = source.indexOf("admin.auth().deleteUser(uid)");
  assert.ok(start > 0 && end > start);
  const block = source.slice(start, end);
  assert.match(block, /} catch \(error\) {/);
  assert.ok(
    !/throw /.test(block),
    "파일 삭제 쪽에서 던지면 탈퇴가 막힌다"
  );
  // 못 지운 것은 흔적을 남긴다. Auth 계정이 사라지면 이게 유일한 기록이다.
  assert.match(block, /collection\("r2_orphans"\)/);
});

// 시크릿을 안 걸면 R2 자격이 없어 런타임에서 삭제가 전부 실패한다.
test("R2 시크릿과 넉넉한 시간을 건다", () => {
  assert.match(source, /secrets: r2Secrets/);
  assert.match(source, /timeoutSeconds: 300/);
});
