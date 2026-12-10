// 커뮤니티 글 목록이 쓰는 글쓴이 이름·사진 풀기(반복 733).
//
// `_postAuthor`의 `post.authorId == currentUser.id`(내 글인지)를 `!=`로 바꿔도
// 통과했다. `liveCommunityAuthor`는 따로 묶였지만, 그것에 '내 글'을 맞게
// 넘기는 이 자리는 아무도 안 봤다. 뒤집으면 **내 글엔 옛 이름이, 남의 글엔
// 내 이름이 붙는다.**
//
// 실행: flutter test test/features/community/resolve_author_name_test.dart
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/infrastructure/services/firebase/firebase_user_service.dart';
import 'package:parrokit/core/state/provider/user_provider.dart';
import 'package:parrokit/data/models/post.dart';
import 'package:parrokit/data/models/user.dart';
import 'package:parrokit/features/community/shell/data/repositories/community_repository.dart';
import 'package:parrokit/features/community/shell/presentation/providers/community_provider.dart';
import 'package:parrokit/features/community/shell/presentation/utils/community_post_ui_utils.dart';

class _User extends ChangeNotifier implements UserProvider {
  @override
  AppUser? get currentUser => const AppUser(
      id: 'me', displayName: '새 이름', photoUrl: 'https://x/new.png');

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Post _post(String author) => Post(
      id: 'p',
      postType: 'board',
      category: '자유',
      title: 't',
      content: 'c',
      authorId: author,
      authorNickname: '글에 박힌 이름',
      authorAvatarUrl: 'https://x/old.png',
      snippet: 's',
    );

void main() {
  late CommunityProvider community;

  setUp(() {
    final firestore = FakeFirebaseFirestore();
    community = CommunityProvider(
      repository: CommunityRepository(firestore: firestore),
      userService: FirebaseUserService(firestore: firestore),
    );
  });

  String name(Post post) => resolveCommunityAuthorName(
      post: post, provider: community, userProvider: _User());
  String? photo(Post post) => resolveCommunityAuthorAvatarUrl(
      post: post, provider: community, userProvider: _User());

  test('내 글이면 내 지금 이름·사진', () {
    expect(name(_post('me')), '새 이름');
    expect(photo(_post('me')), 'https://x/new.png');
  });

  test('남의 글은 내 이름을 쓰지 않는다(못 읽었으면 박힌 값)', () {
    expect(name(_post('other')), '글에 박힌 이름');
    expect(photo(_post('other')), 'https://x/old.png');
  });
}
