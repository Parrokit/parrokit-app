/// 사람 문서 아래 하위 컬렉션 이름(정리 잡 반복 138).
///
/// **한 이름을 세 곳이 쓴다**: 쓰는 쪽
/// (`community_repository_user_action.dart`), 읽는 쪽
/// (`activity_repository_impl.dart`), 그리고 `firestore.rules`.
///
/// 어긋나면 조용하다.
/// - 쓰는 쪽과 읽는 쪽이 다르면 **활동 목록(공감한 글·스크랩)이 빈다** —
///   눌렀을 때는 멀쩡히 되고 목록만 비어서, 쓰기가 안 된 것처럼 보인다
/// - 규칙과 다르면 **permission-denied**로 눌리지도 않는다
///
/// 그래서 앱 쪽 두 자리는 여기서 꺼내고, 규칙과 같은지는 테스트가 본다
/// (`test/features/community/activity_collection_parity_test.dart`).
library;

/// 공감한 글. `users/{uid}/likes/{postId}`
const String likesCollection = 'likes';

/// 스크랩한 글. `users/{uid}/scraps/{postId}`
const String scrapsCollection = 'scraps';

/// 공감한 댓글. `users/{uid}/comment_likes/{commentId}`
///
/// 쓰는 쪽은 `community_repository_comment.dart`, 읽는 쪽은 활동 목록이다
/// (정리 잡 반복 139).
const String commentLikesCollection = 'comment_likes';

/// 글에 달린 댓글. `posts/{postId}/comments/{commentId}`
///
/// 위의 것들과 달리 **사람 문서가 아니라 글 문서 아래**다. 활동 목록은
/// 공감한 댓글을 보여 주려고 이 자리에서 댓글을 다시 읽는다.
const String commentsCollection = 'comments';

/// 투표한 글. `users/{uid}/voted_posts/{postId}`
///
/// 쓰는 쪽은 `community_repository_vote.dart`, 읽는 쪽은 활동 목록과
/// '내 투표 다시 보기'다(정리 잡 반복 140).
const String votedPostsCollection = 'voted_posts';

/// 투표한 때. 활동 목록이 **이 칸으로 줄을 세운다**(`orderBy`).
///
/// 쓰는 쪽이 이 칸을 안 담으면 **그 줄이 목록에 아예 안 나온다** — Firestore의
/// `orderBy`는 그 칸이 없는 문서를 건너뛴다. 터지지도 않고 조용하다.
const String votedAtField = 'votedAt';

/// 고른 항목의 번호. '내 투표 다시 보기'가 이 칸을 읽어 어느 쪽을 골랐는지
/// 보여 준다. 없으면 **투표한 티가 안 난다.**
const String selectedOptionField = 'selectedOption';

/// 알림. `users/{uid}/notifications/{notificationId}`
///
/// **만드는 쪽은 서버다**(`functions/src/communityNotifications.ts`). 앱은
/// 읽고, 읽음으로 바꾸고, 지운다. 이름이 어긋나면 **알림이 영영 안 온다** —
/// 서버는 멀쩡히 쓰는데 앱이 다른 자리를 보고 있어서 조용히 빈다
/// (정리 잡 반복 141).
const String notificationsCollection = 'notifications';

/// 읽었는가. `users/{uid}/notifications/{id}`의 칸.
///
/// 이 칸 하나가 **안 읽은 알림이 몇 개인지**를 정한다. 어긋나면 양쪽으로
/// 조용히 틀린다.
/// - 뱃지 숫자를 다시 세는 쪽(`firebase_user_service.syncUnreadNotificationCount`)이
///   `where(isRead, false)`로 **조회**한다. Firestore의 `where`는 그 칸이 없는
///   문서를 **안 돌려준다** — 이름이 어긋나면 세어 본 값이 늘 0이 되고
///   **종이 안 울린다**
/// - 읽는 쪽(`CommunityNotificationModel.fromJson`)은 없으면 `false`로 본다 —
///   이름이 어긋나면 **읽은 알림도 영영 안 읽은 것처럼** 남는다
///
/// 서버가 쓰는 이름과 같은지는 테스트가 본다
/// (`test/features/community/notification_unread_parity_test.dart`).
const String isReadField = 'isRead';
