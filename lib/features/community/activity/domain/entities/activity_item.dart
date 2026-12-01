class ActivityItem {
  final String id;
  final String sourcePostId;
  final String title;
  final String content;
  final DateTime createdAt;
  /// 게시판 종류. `boardPostType`·`questionPostType`·`votePostType` 중 하나
  /// (`lib/data/models/post.dart`). 전에는 줄 끝 주석에 글자를 적어 두었는데,
  /// 값이 바뀌어도 주석은 안 따라온다.
  final String boardType;
  final String activityType; // 'written', 'commented', etc.
  final int likeCount;
  final int commentCount;
  final int viewCount;

  const ActivityItem({
    required this.id,
    required this.sourcePostId,
    required this.title,
    required this.content,
    required this.createdAt,
    required this.boardType,
    required this.activityType,
    this.likeCount = 0,
    this.commentCount = 0,
    this.viewCount = 0,
  });
}
