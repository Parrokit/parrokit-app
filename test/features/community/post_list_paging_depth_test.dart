// 글 목록 이어 읽기는 목록 자체의 세로 스크롤만 본다(정리 잡 반복 674).
//
// `notification.depth != 0 || axis != vertical`이면 무시한다. 목록 안에 든
// 안쪽 스크롤(사진 줄 같은 가로, 안에 든 세로)을 아무도 안 봐서 `||`를 `&&`로
// 바꿔도 통과했다 - 그러면 안쪽 스크롤이 끝에 닿기만 해도 다음 쪽을 읽는다.
//
// 실행: flutter test test/features/community/post_list_paging_depth_test.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/infrastructure/services/firebase/firebase_user_service.dart';
import 'package:parrokit/features/community/shared/presentation/widgets/post_list_paging.dart';
import 'package:parrokit/features/community/shell/data/repositories/community_repository.dart';
import 'package:parrokit/features/community/shell/presentation/providers/community_provider.dart';
import 'package:provider/provider.dart';

class _Repo extends CommunityRepository {
  _Repo() : super(firestore: FakeFirebaseFirestore());
  int reads = 0;

  @override
  Future<PostPage> getPosts({
    String postType = 'board',
    int limit = 10,
    DocumentSnapshot? startAfter,
  }) async {
    reads++;
    return const PostPage(posts: [], lastDocument: null, hasMore: true);
  }
}

void main() {
  late _Repo repo;

  Future<void> show(WidgetTester tester, Widget list) async {
    repo = _Repo();
    final community = CommunityProvider(
      repository: repo,
      userService: FirebaseUserService(firestore: FakeFirebaseFirestore()),
    );
    await tester.pumpWidget(ChangeNotifierProvider<CommunityProvider>.value(
      value: community,
      child: MaterialApp(home: Scaffold(body: PostListPaging(child: list))),
    ));
  }

  Widget tall(int i) => SizedBox(height: 100, child: Text('줄 $i'));

  testWidgets('목록 안 세로 스크롤이 끝에 닿아도 읽지 않는다', (tester) async {
    await show(
      tester,
      ListView(children: [
        SizedBox(
          height: 300,
          child: ListView(
              key: const ValueKey('inner'),
              children: [for (var i = 0; i < 30; i++) tall(i)]),
        ),
      ]),
    );
    await tester.drag(
        find.byKey(const ValueKey('inner')), const Offset(0, -2700));
    await tester.pumpAndSettle();
    expect(repo.reads, 0);
  });

  testWidgets('가로 스크롤이 끝에 닿아도 읽지 않는다', (tester) async {
    await show(
      tester,
      ListView(
        key: const ValueKey('row'),
        scrollDirection: Axis.horizontal,
        children: [
          for (var i = 0; i < 30; i++) const SizedBox(width: 100),
        ],
      ),
    );
    await tester.drag(
        find.byKey(const ValueKey('row')), const Offset(-2700, 0));
    await tester.pumpAndSettle();
    expect(repo.reads, 0);
  });

  testWidgets('목록 자체의 세로 스크롤이 끝에 가까우면 읽는다', (tester) async {
    await show(
      tester,
      ListView(
        key: const ValueKey('list'),
        children: [for (var i = 0; i < 30; i++) tall(i)],
      ),
    );
    await tester.drag(
        find.byKey(const ValueKey('list')), const Offset(0, -2500));
    await tester.pumpAndSettle();
    expect(repo.reads, greaterThan(0));
  });
}
