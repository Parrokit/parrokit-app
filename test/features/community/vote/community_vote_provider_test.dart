// 투표: 내 표 불러오기와 투표의 낙관적 반영·되돌리기(정리 잡 반복 250).
//
// `community_provider_vote.dart`는 48줄 중 37줄이 안 돌았다. 투표는 서버 대답을
// 기다리지 않고 먼저 내 표를 켜 둔다. 실패하면 되돌려야 하는데, 안 되돌리면
// 표를 못 던졌는데 던진 것처럼 결과 화면이 뜬다.
//
// - 투표: 먼저 내 표를 켜고, 성공하면 고른 보기 수를 하나 올린다
// - 실패: 내 표를 처음(없음·앞 표)으로 되돌리고 사람 말로 적는다
// - 보기 번호가 범위 밖이면 수를 건드리지 않는다
// - 가짜 글(개발 빌드)은 서버에 쓰지 않고 앱 안에서만 반영한다
// - 내 표 불러오기: 목록의 투표 글만 묻는다 / 투표한 글이 없으면 비운다 /
//   목록에 없는 투표한 글은 읽어 붙인다
//
// 실행: flutter test test/features/community/vote/community_vote_provider_test.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/infrastructure/services/firebase/firebase_user_service.dart';
import 'package:parrokit/data/models/post.dart';
import 'package:parrokit/data/models/vote_option.dart';
import 'package:parrokit/features/community/shell/data/repositories/community_repository.dart';
import 'package:parrokit/features/community/shell/presentation/providers/community_provider.dart';

class _Repo extends CommunityRepository {
  _Repo() : super(firestore: FakeFirebaseFirestore());

  List<Post> page = [];
  final byId = <String, Post>{};
  List<String> voted = [];
  Map<String, int> mine = {};
  final calls = <String>[];
  Object? voteFails;

  @override
  Future<PostPage> getPosts({
    String postType = 'board',
    int limit = 10,
    DocumentSnapshot? startAfter,
  }) async =>
      PostPage(posts: page, lastDocument: null, hasMore: false);

  @override
  Future<Post?> getPostById(String postId) async {
    calls.add('byId $postId');
    return byId[postId];
  }

  @override
  Future<void> votePost(String postId, String userId, int optionIndex) async {
    calls.add('vote $postId $userId $optionIndex');
    if (voteFails != null) throw voteFails!;
  }

  @override
  Future<Map<String, int>> getMyVotes(
      String userId, List<String> postIds) async {
    calls.add('myVotes $userId ${postIds.join(',')}');
    return {
      for (final id in postIds)
        if (mine.containsKey(id)) id: mine[id]!
    };
  }

  @override
  Future<List<String>> getVotedPostIds(String userId) async => voted;
}

Post _vote(String id, {List<int> counts = const [0, 0]}) => Post(
      id: id,
      postType: votePostType,
      category: '자유',
      title: id,
      content: '',
      authorId: 'a',
      authorNickname: 'a',
      snippet: id,
      voteOptions: [
        for (var i = 0; i < counts.length; i++)
          VoteOption(id: 'o$i', text: '보기 $i', count: counts[i]),
      ],
    );

Post _board(String id) => Post(
      id: id,
      postType: 'board',
      category: '자유',
      title: id,
      content: '',
      authorId: 'a',
      authorNickname: 'a',
      snippet: id,
    );

void main() {
  late _Repo repo;
  late CommunityProvider provider;

  setUp(() {
    repo = _Repo();
    provider = CommunityProvider(
      repository: repo,
      userService: FirebaseUserService(firestore: FakeFirebaseFirestore()),
    );
  });

  Future<void> load(List<Post> posts) async {
    repo.page = posts;
    await provider.fetchPosts(refresh: true, postType: votePostType);
  }

  List<int> counts(String id) => [
        for (final o
            in provider.posts.firstWhere((p) => p.id == id).voteOptions!)
          o.count
      ];

  group('투표', () {
    test('성공하면 내 표를 켜고 고른 보기 수를 하나 올린다', () async {
      await load([
        _vote('v1', counts: [2, 5])
      ]);
      expect(await provider.votePost('v1', 1, 'me'), isTrue);
      expect(repo.calls, contains('vote v1 me 1'));
      expect(provider.myVotes['v1'], 1);
      expect(counts('v1'), [2, 6]);
      expect(provider.isLoading, isFalse);
      expect(provider.errorMessage, isNull);
    });

    test('서버 대답 전에 내 표를 먼저 켠다', () async {
      await load([_vote('v1')]);
      final voting = provider.votePost('v1', 0, 'me');
      expect(provider.myVotes['v1'], 0);
      expect(provider.isLoading, isTrue);
      await voting;
    });

    test('실패하면 처음 표가 없던 것으로 되돌리고 사람 말로', () async {
      await load([
        _vote('v1', counts: [1, 1])
      ]);
      repo.voteFails = Exception('boom');
      expect(await provider.votePost('v1', 0, 'me'), isFalse);
      expect(provider.myVotes.containsKey('v1'), isFalse);
      expect(counts('v1'), [1, 1]);
      expect(provider.errorMessage, '투표하지 못했어요. 잠시 뒤 다시 해 주세요.');
      expect(provider.isLoading, isFalse);
    });

    test('실패하면 앞 표로 되돌린다', () async {
      await load([_vote('v1')]);
      provider.myVotes['v1'] = 1;
      repo.voteFails = Exception('x');
      await provider.votePost('v1', 0, 'me');
      expect(provider.myVotes['v1'], 1);
    });

    test('보기 번호가 범위 밖이면 수를 건드리지 않는다', () async {
      await load([
        _vote('v1', counts: [3, 4])
      ]);
      expect(await provider.votePost('v1', 5, 'me'), isTrue);
      expect(counts('v1'), [3, 4]);
      expect(await provider.votePost('v1', -1, 'me'), isTrue);
      expect(counts('v1'), [3, 4]);
    });

    // 범위의 양 끝(정리 잡 반복 618). 위 테스트는 1번과 5·-1만 봐서
    // `>= 0`을 `> 0`으로, `< length`를 `<= length`로 바꿔도 통과했다 - 그러면
    // 첫 보기에 투표해도 수가 안 오르거나, 딱 보기 수인 번호에서 터진다.
    test('첫 보기(0번)도 수를 올리고, 딱 보기 수인 번호는 건드리지 않는다', () async {
      await load([
        _vote('v1', counts: [3, 4])
      ]);
      expect(await provider.votePost('v1', 0, 'me'), isTrue);
      expect(counts('v1'), [4, 4]);
      expect(await provider.votePost('v1', 2, 'me'), isTrue);
      expect(counts('v1'), [4, 4]);
    });

    test('목록에 없는 글이어도 넘어지지 않는다', () async {
      expect(await provider.votePost('nowhere', 0, 'me'), isTrue);
      expect(provider.myVotes['nowhere'], 0);
    });

    test('가짜 글은 서버에 쓰지 않고 앱 안에서만 반영한다', () async {
      await load([
        _vote('debug-fake-1', counts: [0, 0])
      ]);
      expect(await provider.votePost('debug-fake-1', 0, 'me'), isTrue);
      expect(repo.calls.where((c) => c.startsWith('vote')), isEmpty);
      expect(counts('debug-fake-1'), [1, 0]);
    });
  });

  group('내 표 불러오기', () {
    test('목록의 투표 글만 묻고 더해 둔다', () async {
      repo.page = [_vote('v1'), _board('b1'), _vote('v2')];
      await provider.fetchPosts(refresh: true, postType: votePostType);
      repo.mine = {'v2': 1};
      await provider.fetchMyVotes('me');
      expect(repo.calls.last, 'myVotes me v1,v2');
      expect(provider.myVotes, {'v2': 1});
    });

    test('투표 글이 없으면 묻지 않는다', () async {
      await provider.fetchMyVotes('me');
      expect(repo.calls, isEmpty);
    });

    test('투표한 글 목록을 집합으로', () async {
      repo.voted = ['v1', 'v1', 'v2'];
      expect(await provider.getVotedPostIdSet('me'), {'v1', 'v2'});
    });

    test('투표한 글이 없으면 내 표를 비운다', () async {
      provider.myVotes['old'] = 0;
      await provider.ensureVotedPostsLoaded('me');
      expect(provider.myVotes, isEmpty);
    });

    test('목록에 없는 투표한 글은 읽어 붙이고 내 표를 새로 채운다', () async {
      await load([_vote('v1')]);
      provider.myVotes['stale'] = 1;
      repo.voted = ['v1', 'v9'];
      repo.byId['v9'] = _vote('v9');
      repo.mine = {'v1': 0, 'v9': 1};
      await provider.ensureVotedPostsLoaded('me');
      expect(repo.calls, contains('byId v9'));
      expect(repo.calls, isNot(contains('byId v1')));
      expect(provider.posts.map((p) => p.id), containsAll(['v1', 'v9']));
      expect(provider.myVotes, {'v1': 0, 'v9': 1});
    });
  });
}
