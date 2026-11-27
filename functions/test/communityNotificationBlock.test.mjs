// 차단한 사람의 댓글은 알리지 않는다(6차 반복 62).
//
// 차단하면 그 사람의 글과 댓글은 앱 화면에서 가려지는데, 알림은 그것을 몰라서
// 푸시가 그대로 왔다. 가려 놓고 계속 울리면 차단이 반쪽이다.
import {strict as assert} from "node:assert";
import {test} from "node:test";

import {blocksActor} from "../lib/communityBlock.js";

test("차단 목록에 있으면 알리지 않는다", () => {
  assert.equal(blocksActor(["a", "b"], "b"), true);
});

test("차단 목록에 없으면 알린다", () => {
  assert.equal(blocksActor(["a", "b"], "c"), false);
});

test("차단 목록이 없거나 이상한 값이면 알린다", () => {
  for (const value of [undefined, null, "a", 3, {}, {0: "a"}]) {
    assert.equal(blocksActor(value, "a"), false, String(value));
  }
});

test("빈 목록이면 알린다", () => {
  assert.equal(blocksActor([], "a"), false);
});

// 글쓴이를 모르면 차단 여부를 따질 수 없다. 알림 쪽으로 둔다.
test("댓글 쓴 사람이 비면 알린다", () => {
  assert.equal(blocksActor(["", "a"], ""), false);
});
