// 칸이 빠진 알림 문서를 읽는 기본값(정리 잡 반복 852).
//
// `CommunityNotificationModel.fromJson`을 부르는 테스트는 시각 칸만 보거나
// 칸을 다 채운 문서만 썼다. 그래서 받는 사람·글·보낸 사람·제목·본문의 빈 칸
// `?? ''`을 `?? 'x'`로 바꿔도 다 통과했다 - 그러면 칸 없는 옛 알림이 'x'라는
// 글로 데려가고, 목록에 'x' 제목과 본문이 뜬다.
//
// 실행: flutter test test/features/community/notification/data/notification_model_defaults_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/data/models/post.dart';
import 'package:parrokit/features/community/notification/data/models/community_notification_model.dart';

void main() {
  test('칸이 빠진 알림은 빈 글·기본 종류·안 읽음으로 읽는다', () {
    final n = CommunityNotificationModel.fromJson(
        id: 'n1', json: const <String, dynamic>{});

    expect(n.id, 'n1');
    expect(n.recipientUserId, '');
    expect(n.notificationType, 'post_comment');
    expect(n.boardType, boardPostType);
    expect(n.postId, '');
    expect(n.commentId, isNull);
    expect(n.parentCommentId, isNull);
    expect(n.actorId, '');
    expect(n.actorDisplayName, isNull);
    expect(n.title, '');
    expect(n.body, '');
    expect(n.isRead, isFalse);
    expect(n.readAt, isNull);
  });
}
