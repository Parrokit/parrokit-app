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
