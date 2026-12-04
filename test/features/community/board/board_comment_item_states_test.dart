// 게시판 댓글 한 줄의 상태별 모양(정리 잡 반복 506).
//
// 좋아요 수는 `board_comment_like_test`가 본다. 남은 것: '작성자'·'내 댓글'
// 꼬리표, 차단한 사람·지운 댓글, 답글의 '@이름', 사진을 못 받았을 때의 그림.
// 틀리면 차단한 사람의 이름·글·사진이 보이거나, 지운 댓글에 단추가 남아
// 눌린다.
//
// 실행: flutter test test/features/community/board/board_comment_item_states_test.dart
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/shared/theme/app_theme.dart';
import 'package:parrokit/core/shared/theme/app_tokens.dart';
import 'package:parrokit/data/models/comment.dart';
import 'package:parrokit/features/community/board/presentation/widgets/board_comment_item.dart';
import 'package:parrokit/features/community/shared/presentation/community_delete_text.dart';

const _photo = 'https://x/a.png';

Comment _comment({String status = 'active', String? replyTo}) => Comment(
      id: 'c1',
      authorId: 'u1',
      authorNickname: '앵무',
      authorAvatarUrl: _photo,
      content: '저도 해 보고 있어요!',
      replyToNickname: replyTo,
      status: status,
    );

void main() {
  late List<String> taps;
  setUp(() => taps = []);

  Future<void> pump(WidgetTester tester, Comment comment,
      {bool isReply = false,
      bool isAuthor = false,
      bool isBlocked = false,
      bool isMyComment = false}) async {
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(
        body: BoardCommentItem(
          comment: comment,
          isReply: isReply,
          isAuthor: isAuthor,
          isBlocked: isBlocked,
          isMyComment: isMyComment,
          isLiked: false,
          currentUser: null,
          cachedUser: null,
          onLike: () => taps.add('like'),
          onReply: () => taps.add('reply'),
          onMore: () => taps.add('more'),
          formatTimeAgo: (_) => '방금',
        ),
      ),
    ));
  }

  testWidgets('글쓴이의 댓글이면 작성자 꼬리표(내 것이어도 내 댓글은 안 붙는다)', (tester) async {
    await pump(tester, _comment(), isAuthor: true, isMyComment: true);
    expect(find.text('작성자'), findsOneWidget);
    expect(find.text('내 댓글'), findsNothing);
  });

  testWidgets('내 댓글이면 내 댓글 꼬리표', (tester) async {
    await pump(tester, _comment(), isMyComment: true);
    expect(find.text('내 댓글'), findsOneWidget);
    expect(find.text('작성자'), findsNothing);
  });

  testWidgets('남의 보통 댓글은 꼬리표 없이 이름·시간·글·단추', (tester) async {
    await pump(tester, _comment());
    expect(find.text('앵무'), findsOneWidget);
    expect(find.text('방금'), findsOneWidget);
    expect(find.text('저도 해 보고 있어요!'), findsOneWidget);
    expect(find.text('작성자'), findsNothing);
    expect(find.text('내 댓글'), findsNothing);
    await tester.tap(find.byTooltip('댓글 옵션'));
    expect(taps, ['more']);
  });

  testWidgets('차단한 사람이면 이름·글·사진을 가리고 꼬리표·시간·단추가 없다', (tester) async {
    await pump(tester, _comment(),
        isBlocked: true, isAuthor: true, isMyComment: true);
    expect(find.text(blockedAuthorName), findsOneWidget);
    expect(find.text(blockedCommentText), findsOneWidget);
    expect(find.text('앵무'), findsNothing);
    expect(find.text('저도 해 보고 있어요!'), findsNothing);
    expect(find.byType(CachedNetworkImage), findsNothing);
    expect(find.byIcon(Icons.block_rounded), findsOneWidget);
    expect(find.text('작성자'), findsNothing);
    expect(find.text('내 댓글'), findsNothing);
    expect(find.text('방금'), findsNothing);
    expect(find.byTooltip('좋아요'), findsNothing);
    expect(find.byTooltip('댓글 옵션'), findsNothing);
  });

  testWidgets('지운 댓글은 이름·사진·시간·단추 없이 옅은 안내 한 줄', (tester) async {
    await pump(tester, _comment(status: 'deleted'),
        isAuthor: true, isMyComment: true);
    final text = tester.widget<Text>(find.text(deletedCommentText));
    final tokens = tester.element(find.byType(BoardCommentItem)).tokens;
    expect(text.style?.color, tokens.textDisabled);
    expect(find.text('앵무'), findsNothing);
    expect(find.byType(CachedNetworkImage), findsNothing);
    expect(find.byIcon(Icons.person), findsNothing);
    expect(find.text('작성자'), findsNothing);
    expect(find.text('방금'), findsNothing);
    expect(find.byTooltip('좋아요'), findsNothing);
    expect(find.byTooltip('댓글 옵션'), findsNothing);
  });

  testWidgets('답글이면 누구에게 다는지 @이름을 적는다(답글일 때만)', (tester) async {
    await pump(tester, _comment(replyTo: '참새'), isReply: true);
    expect(find.text('@참새'), findsOneWidget);
    await pump(tester, _comment(replyTo: '참새'));
    expect(find.text('@참새'), findsNothing);
    await pump(tester, _comment(replyTo: '참새'), isReply: true, isBlocked: true);
    expect(find.text('@참새'), findsNothing);
  });

  for (final (isReply, size) in [(false, 26.0), (true, 20.0)]) {
    testWidgets('사진을 못 받으면 사람 아이콘(답글 $isReply면 $size)', (tester) async {
      await pump(tester, _comment(), isReply: isReply);
      final image =
          tester.widget<CachedNetworkImage>(find.byType(CachedNetworkImage));
      expect(image.imageUrl, _photo);
      final ctx = tester.element(find.byType(CachedNetworkImage));
      final error = image.errorWidget!(ctx, _photo, Exception('404'));
      await tester.pumpWidget(
          MaterialApp(theme: AppTheme.light, home: Scaffold(body: error)));
      final icon = tester.widget<Icon>(find.byIcon(Icons.person));
      expect(icon.size, size);
      expect(icon.color, tester.element(find.byType(Icon)).tokens.textDisabled);
    });
  }
}
