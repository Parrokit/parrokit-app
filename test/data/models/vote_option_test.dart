// 투표 항목 모델: JSON 읽기·쓰기(정리 잡 반복 282).
//
// `VoteOption`은 글(`Post.voteOptions`)에 실려 Firestore에 오간다. 투표 저장소는 이 모양 그대로
// `count`를 올린다(`community_repository_vote.dart`). 틀리면 표 수가 0으로 보이거나 항목 글이 빈다.
//
// - 읽기: 없는 칸은 빈 글·0, 수는 소수로 와도 정수로
// - 쓰기: id·글·수 세 칸, 다시 읽으면 같다 / 글에 실려 오가도 같다
// - `copyWith`는 지금 **부르는 곳이 없다**(lib grep 0) — 지우지 않고 적어 둔다
//
// 실행: flutter test test/data/models/vote_option_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/data/models/post.dart';
import 'package:parrokit/data/models/vote_option.dart';

void main() {
  test('읽기: 없는 칸은 빈 글·0, 수는 정수로', () {
    final empty = VoteOption.fromJson(const {});
    expect([empty.id, empty.text, empty.count], ['', '', 0]);
    final full =
        VoteOption.fromJson(const {'id': 'o1', 'text': '가', 'count': 3.0});
    expect([full.id, full.text, full.count], ['o1', '가', 3]);
  });

  test('쓰기: 세 칸, 다시 읽으면 같다', () {
    const o = VoteOption(id: 'o1', text: '가', count: 5);
    expect(o.toJson(), {'id': 'o1', 'text': '가', 'count': 5});
    final back = VoteOption.fromJson(o.toJson());
    expect([back.id, back.text, back.count], ['o1', '가', 5]);
    expect(const VoteOption(id: 'x', text: 'y').count, 0);
  });

  test('글에 실려 오가도 같다', () {
    const post = Post(
      id: 'v1',
      postType: votePostType,
      category: '자유',
      title: '투표',
      content: '',
      authorId: 'a',
      authorNickname: 'a',
      snippet: '',
      voteOptions: [
        VoteOption(id: 'o0', text: '가', count: 2),
        VoteOption(id: 'o1', text: '나'),
      ],
    );
    final back = Post.fromJson(post.toJson());
    expect(back.voteOptions!.map((o) => (o.id, o.text, o.count)),
        [('o0', '가', 2), ('o1', '나', 0)]);
  });

  test('copyWith는 준 칸만 바꾼다(부르는 곳 없음)', () {
    const o = VoteOption(id: 'o1', text: '가', count: 1);
    final next = o.copyWith(count: 2);
    expect([next.id, next.text, next.count], ['o1', '가', 2]);
  });
}
