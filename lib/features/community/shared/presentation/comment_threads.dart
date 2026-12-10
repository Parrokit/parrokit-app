import 'package:parrokit/data/models/comment.dart';

/// 댓글 하나와 그 아래 달린 답글들.
typedef CommentThread = ({Comment parent, List<Comment> replies});

/// 댓글 목록을 '댓글과 그 답글' 묶음으로 엮는다(정리 잡 반복 364).
///
/// 서버는 댓글과 답글을 한 줄로 준다(쓴 차례). 화면은 답글을 **제 댓글 바로
/// 아래**에 놓아야 한다. 전에는 이 엮는 줄을 게시판·질문·투표 글 보기 셋이
/// 저마다 적고 있었다 — 하나만 어긋나면 그 화면에서만 답글이 엉뚱한 댓글
/// 밑에 붙거나 사라진다.
///
/// 규칙(지금 동작을 그대로 옮겼다):
/// - 댓글(`parentId`가 없는 것)은 받은 차례 그대로
/// - 답글은 제 댓글 밑에, 받은 차례 그대로
/// - **제 댓글이 목록에 없는 답글은 버린다.** 답글에 단 답글도 마찬가지다 —
///   답글은 댓글이 아니라서 묶음의 머리가 되지 못한다
List<CommentThread> threadComments(List<Comment> comments) {
  final replies = comments.where((c) => c.parentId != null).toList();
  return [
    for (final parent in comments.where((c) => c.parentId == null))
      (
        parent: parent,
        replies: replies.where((c) => c.parentId == parent.id).toList(),
      ),
  ];
}
