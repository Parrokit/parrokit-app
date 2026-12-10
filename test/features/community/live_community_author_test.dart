// 글·댓글 쓴 사람의 **지금** 이름과 사진을 고르는 식이 한 곳이다(정리 잡 반복 402).
//
// 이 식이 게시판 글·게시판 댓글·질문·답변·투표 댓글·목록 타일에 저마다 손으로
// 적혀 있었다. 투표 댓글만 빠뜨려서 이름이나 사진을 바꿔도 옛 것이 남았다
// (6차 반복 80). 지금은 `liveCommunityAuthor` 하나로 고른다.
//
// 실행: flutter test test/features/community/live_community_author_test.dart
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/data/models/comment.dart';
import 'package:parrokit/data/models/post.dart';
import 'package:parrokit/data/models/user.dart';
import 'package:parrokit/features/community/board/presentation/widgets/board_comment_item.dart';
import 'package:parrokit/features/community/board/presentation/widgets/board_post_author_row.dart';
import 'package:parrokit/features/community/shared/presentation/community_delete_text.dart';
import 'package:parrokit/features/community/shell/presentation/utils/community_post_ui_utils.dart';

const me = AppUser(id: 'me', displayName: '새 이름', photoUrl: 'https://x/me.png');
const other =
    AppUser(id: 'u2', displayName: '민아', photoUrl: 'https://x/u2.png');
const nameless = AppUser(id: 'u3');

({String name, String? photoUrl}) pick({
  required bool isMine,
  AppUser? currentUser = me,
  AppUser? cached = other,
}) =>
    liveCommunityAuthor(
      isMine: isMine,
      currentUser: currentUser,
      cached: cached,
      storedName: '박힌 이름',
      storedPhotoUrl: 'https://x/old.png',
    );

void main() {
  group('liveCommunityAuthor', () {
    test('내 것이면 내 계정 값을 쓰고, 읽어 둔 값은 보지 않는다', () {
      final author = pick(isMine: true);
      expect(author.name, '새 이름');
      expect(author.photoUrl, 'https://x/me.png');
    });

    test('남의 것이면 읽어 둔 그 사람 값을 쓰고, 내 계정은 보지 않는다', () {
      final author = pick(isMine: false);
      expect(author.name, '민아');
      expect(author.photoUrl, 'https://x/u2.png');
    });

    test('아직 못 읽었으면 박힌 값으로 돌아간다', () {
      final author = pick(isMine: false, cached: null);
      expect(author.name, '박힌 이름');
      expect(author.photoUrl, 'https://x/old.png');
    });

    test('계정에 이름·사진이 비었으면 그 칸만 박힌 값으로', () {
      expect(pick(isMine: true, currentUser: nameless).name, '박힌 이름');
      expect(
          pick(isMine: false, cached: nameless).photoUrl, 'https://x/old.png');
      const photoOnly = AppUser(id: 'u4', photoUrl: 'https://x/u4.png');
      final mixed = pick(isMine: false, cached: photoOnly);
      expect(mixed.name, '박힌 이름');
      expect(mixed.photoUrl, 'https://x/u4.png');
    });
  });

  group('게시판 글 머리', () {
    const post = Post(
      id: 'p1',
      postType: 'board',
      category: '자유',
      title: '제목',
      content: '내용',
      authorId: 'u2',
      authorNickname: '박힌 이름',
      snippet: '내용',
    );

    Future<void> pump(WidgetTester tester,
            {required bool isMe, AppUser? cached}) =>
        tester.pumpWidget(MaterialApp(
          home: Scaffold(
            body: BoardPostAuthorRow(
              post: post,
              currentUser: me,
              cachedAuthor: cached,
              isMe: isMe,
              timeAgoText: '방금',
            ),
          ),
        ));

    testWidgets('내 글이면 내 지금 이름', (tester) async {
      await pump(tester, isMe: true, cached: other);
      expect(find.text('새 이름'), findsOneWidget);
    });

    testWidgets('남의 글이면 읽어 둔 이름, 없으면 박힌 이름', (tester) async {
      await pump(tester, isMe: false, cached: other);
      expect(find.text('민아'), findsOneWidget);

      await pump(tester, isMe: false);
      expect(find.text('박힌 이름'), findsOneWidget);
      // 사진도 없으니 사람 아이콘이다.
      expect(find.byIcon(Icons.person), findsOneWidget);
    });
  });

  group('게시판 댓글', () {
    const comment = Comment(
      id: 'c1',
      authorId: 'u2',
      authorNickname: '박힌 이름',
      content: '댓글',
    );

    Future<void> pump(WidgetTester tester, {required bool isBlocked}) =>
        tester.pumpWidget(MaterialApp(
          home: Scaffold(
            body: BoardCommentItem(
              comment: comment,
              isReply: false,
              isAuthor: false,
              isBlocked: isBlocked,
              isMyComment: false,
              isLiked: false,
              currentUser: me,
              cachedUser: other,
              onLike: () {},
              onReply: () {},
              onMore: () {},
              formatTimeAgo: (_) => '방금',
            ),
          ),
        ));

    testWidgets('읽어 둔 지금 이름을 쓴다', (tester) async {
      await pump(tester, isBlocked: false);
      expect(find.text('민아'), findsOneWidget);
      expect(find.text('박힌 이름'), findsNothing);
    });

    // 지금 값을 보게 되어도 차단 가리기는 그대로다. 이름과 사진 둘 다 가린다.
    testWidgets('차단한 사람은 이름도 사진도 가린다', (tester) async {
      await pump(tester, isBlocked: true);
      expect(find.text(blockedAuthorName), findsOneWidget);
      expect(find.text('민아'), findsNothing);
      expect(find.byIcon(Icons.block_rounded), findsOneWidget);
    });
  });

  // 다시 손으로 적는 자리가 생기면 잡는다. 범위로 본다(반복 101).
  test('커뮤니티 화면이 이름·사진 고르기를 손으로 적지 않는다', () {
    // 보류 중인 고침이 있어 이번에 옮기지 못한 곳. 그 고침을 커밋할 때
    // 옮기고 여기서 지운다.
    const pending = {
      'lib/features/community/vote/presentation/vote_view_screen.dart',
    };
    final handRolled = RegExp(r'\?\.(displayName|photoUrl)\)?\s*(:|\?\?)');
    final offenders = <String>[];
    for (final file in Directory('lib/features/community')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))) {
      final path = file.path;
      if (path.contains('/data/')) continue; // 저장소는 이름을 만든다
      if (path.endsWith('utils/community_post_ui_utils.dart')) continue;
      if (pending.contains(path)) continue;
      if (handRolled.hasMatch(file.readAsStringSync())) offenders.add(path);
    }
    expect(offenders, isEmpty);
    for (final path in pending) {
      expect(File(path).existsSync(), isTrue, reason: '$path가 없어졌다');
    }
  });
}
