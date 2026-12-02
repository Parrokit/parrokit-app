// 글 목록의 공감·스크랩 표시 읽기와 조회수 올리기(정리 잡 반복 264).
//
// `community_provider_user_action.dart`의 `loadUserActionsForPosts`와 조회수 올리기 성공 길이
// 테스트에서 돌지 않았다(공감·스크랩 누르기와 되돌리기는 `community_user_action_rollback_test`).
// 틀리면 목록의 하트가 남의 것으로 켜지거나 조회수가 두 번 오른다.
//
// - 목록 읽기: 글이 없으면 아무 일 없음 / 로그인 안 했으면 모두 꺼짐 / 글마다 읽고, 하나가
//   넘어지면 그 글만 꺼짐 / 값이 없으면 꺼짐
// - 조회수: 처음 보면 서버에 올리고 목록의 수도 +1 / 하루 안에 다시 보면 안 올림 / 가짜 글은
//   서버에 안 씀 / 서버가 넘어져도 넘어지지 않고 수는 그대로 / 목록에 없는 글은 서버만
//
// 실행: flutter test test/features/community/shell/presentation/community_user_action_load_test.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/infrastructure/services/firebase/firebase_user_service.dart';
import 'package:parrokit/data/models/post.dart';
import 'package:parrokit/features/community/shell/data/repositories/community_repository.dart';
import 'package:parrokit/features/community/shell/presentation/providers/community_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Post _post(String id, {int viewCount = 0}) => Post(
      id: id,
      postType: 'board',
      category: '자유',
      title: id,
      content: '',
      authorId: 'a',
      authorNickname: 'a',
      snippet: id,
      viewCount: viewCount,
    );

class _Repo extends CommunityRepository {
  _Repo() : super(firestore: FakeFirebaseFirestore());

  List<Post> posts = [];
  final actions = <String, Map<String, bool>>{};
  final failFor = <String>{};
  final calls = <String>[];
  bool viewFails = false;

  @override
  Future<PostPage> getPosts({
    String postType = 'board',
    int limit = 10,
    DocumentSnapshot? startAfter,
  }) async =>
      PostPage(posts: posts, lastDocument: null, hasMore: false);

  @override
  Future<Map<String, bool>> getUserPostActions(
      String postId, String userId) async {
    calls.add('actions $postId $userId');
    if (failFor.contains(postId)) throw Exception('서버 오류');
    return actions[postId] ?? {};
  }

  @override
  Future<void> incrementViewCount(String postId) async {
    calls.add('view $postId');
    if (viewFails) throw Exception('서버 오류');
  }
}

void main() {
  late _Repo repo;
  late CommunityProvider provider;
  late int notified;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    repo = _Repo();
    provider = CommunityProvider(
      repository: repo,
      userService: FirebaseUserService(firestore: FakeFirebaseFirestore()),
    );
    notified = 0;
    provider.addListener(() => notified++);
  });

  group('목록 표시 읽기', () {
    test('글이 없으면 아무 일 없음', () async {
      await provider.loadUserActionsForPosts(const [], userId: 'me');
      expect(repo.calls, isEmpty);
      expect(notified, 0);
    });

    test('로그인 안 했으면 묻지 않고 모두 꺼짐', () async {
      await provider.loadUserActionsForPosts(['a', 'b']);
      expect(repo.calls, isEmpty);
      expect([provider.isPostLiked('a'), provider.isPostScrapped('b')],
          [false, false]);
      expect(notified, 1);
    });

    test('글마다 읽고, 넘어진 글만 꺼진다', () async {
      repo.actions['a'] = {'isLiked': true, 'isScrapped': false};
      repo.actions['b'] = {'isLiked': true, 'isScrapped': true};
      repo.failFor.add('b');
      repo.actions['c'] = {};
      await provider.loadUserActionsForPosts(['a', 'b', 'c'], userId: 'me');
      expect(repo.calls,
          unorderedEquals(['actions a me', 'actions b me', 'actions c me']));
      expect(provider.isPostLiked('a'), isTrue);
      expect(provider.isPostScrapped('a'), isFalse);
      expect(provider.isPostLiked('b'), isFalse);
      expect(provider.isPostScrapped('b'), isFalse);
      expect(provider.isPostLiked('c'), isFalse, reason: '값이 없으면 꺼짐');
      expect(notified, 1);
    });

    test('앞에 켜져 있던 글도 다시 읽다 넘어지면 꺼진다', () async {
      repo.actions['a'] = {'isLiked': true, 'isScrapped': true};
      await provider.loadUserActionsForPosts(['a'], userId: 'me');
      expect(provider.isPostLiked('a'), isTrue);
      repo.failFor.add('a');
      await provider.loadUserActionsForPosts(['a'], userId: 'me');
      expect(provider.isPostLiked('a'), isFalse);
      expect(provider.isPostScrapped('a'), isFalse);
    });

    test('모르는 글은 꺼짐', () {
      expect(provider.isPostLiked('none'), isFalse);
      expect(provider.isPostScrapped('none'), isFalse);
    });
  });

  group('조회수', () {
    Future<void> load(List<Post> posts) async {
      repo.posts = posts;
      await provider.fetchPosts(refresh: true);
      notified = 0;
    }

    int views(String id) =>
        provider.posts.firstWhere((p) => p.id == id).viewCount;

    test('처음 보면 서버에 올리고 목록의 수도 +1, 하루 안에 다시 보면 안 올림', () async {
      await load([_post('p1', viewCount: 7)]);
      await provider.incrementViewCount('p1', userId: 'me');
      expect(repo.calls, ['view p1']);
      expect(views('p1'), 8);
      expect(notified, 1);

      await provider.incrementViewCount('p1', userId: 'me');
      expect(repo.calls, ['view p1']);
      expect(views('p1'), 8);
    });

    test('가짜 글은 서버에 쓰지 않는다', () async {
      await provider.incrementViewCount('debug-fake-1', userId: 'me');
      expect(repo.calls, isEmpty);
    });

    test('서버가 넘어져도 넘어지지 않고 수는 그대로', () async {
      await load([_post('p1', viewCount: 7)]);
      repo.viewFails = true;
      await provider.incrementViewCount('p1', userId: 'me');
      expect(views('p1'), 7);
      expect(notified, 0);
    });

    test('목록에 없는 글은 서버만 올리고 알리지 않는다', () async {
      await provider.incrementViewCount('elsewhere');
      expect(repo.calls, ['view elsewhere']);
      expect(notified, 0);
    });
  });
}
