// 반복 153에서 변이가 살아남은 두 자리를 묶는다.
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/infrastructure/services/firebase/firebase_user_service.dart';
import 'package:parrokit/data/models/post.dart';
import 'package:parrokit/features/community/shell/data/repositories/community_repository.dart';
import 'package:parrokit/features/community/shell/presentation/missing_post_view.dart';
import 'package:parrokit/features/community/shell/presentation/providers/community_provider.dart';

void main() {
  // 지워진 글 화면이 '이 질문은 지워졌어요'처럼 종류에 맞는 이름을 쓴다.
  // 알림·목록과 같은 말이어야 한다.
  test('없는 글 화면이 종류마다 제 이름을 쓴다', () {
    expect(missingPostWord(questionPostType), '질문');
    expect(missingPostWord(votePostType), '투표');
    expect(missingPostWord(boardPostType), '글');
    expect(missingPostWord('unknown'), '글');
  });

  // 댓글 쓰기는 **들고 있는 글에서** 종류를 꺼내 댓글에 함께 저장한다. 활동의
  // '내가 쓴 댓글'이 그 값으로 거른다(`collectionGroup('comments')
  // .where(postType, ...)`).
  //
  // 들고 있는 글에 없으면(알림으로 바로 연 글 등) **게시판으로 본다.** 그래서
  // 투표·질문에 단 댓글이 게시판 쪽 '내 댓글'로 들어갈 수 있다 - **지금 있는
  // 결함**이다. 고치면 동작이 바뀌므로 정리 잡이 고치지 않고 사용자 몫으로
  // 적었다(`refactor-notes.md` 반복 153). 여기서는 **지금 동작을 못 박는다** -
  // 누가 기울기를 바꾸면 알 수 있게.
  test('들고 있지 않은 글에 단 댓글은 게시판 종류로 저장된다(지금 동작)', () async {
    final firestore = FakeFirebaseFirestore();
    await firestore.collection('posts').doc('p1').set({
      postTypeField: votePostType,
      'commentCount': 0,
    });
    final provider = CommunityProvider(
      repository: CommunityRepository(firestore: firestore),
      userService: FirebaseUserService(firestore: firestore),
    );
    // provider.posts는 비어 있다 - 이 글을 들고 있지 않다.
    expect(provider.posts, isEmpty);

    final ok = await provider.addComment('p1', '댓글',
        authorId: 'u1', authorNickname: '나');
    expect(ok, isTrue);

    final comments =
        await firestore.collection('posts').doc('p1').collection('comments').get();
    expect(comments.docs.single.data()[postTypeField], boardPostType,
        reason: '투표 글인데 게시판으로 저장된다 - 알려진 결함(반복 153)');
  });
}
