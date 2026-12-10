import 'package:parrokit/features/community/activity/domain/entities/activity_item.dart';
import 'package:parrokit/features/community/shared/presentation/community_block_text.dart';
import 'package:parrokit/core/app/router/app_routes.dart';
import 'package:parrokit/features/community/menu/domain/entities/community_menu_entry.dart';
import 'package:parrokit/data/models/post.dart';

// `boardType`은 **게시판 종류 값**이다 - 경로(`/community/activity?boardType=`)로
// 넘어가 활동 목록의 **조회**(`where(postTypeField, isEqualTo: ...)`)에 그대로
// 들어간다. 그래서 공용 값을 쓴다(정리 잡 반복 146).
//
// `colorKey`는 글자만 같고 뜻이 다르다 - 메뉴 줄의 **색을 고르는 열쇠**다.
// 묶으면 색과 서버 값이 한 줄로 엮이므로 그대로 둔다.
class CommunityMenuSectionFactory {
  const CommunityMenuSectionFactory();

  List<CommunityMenuSectionEntry> build() {
    return [
      CommunityMenuSectionEntry(
        title: '나의 활동',
        categories: [
          CommunityMenuCategoryEntry(
            // 탭 이름과 맞춘다(5차). 예전 이름은 '일반 게시판'.
            title: '게시판',
            items: _boardItems(),
          ),
          CommunityMenuCategoryEntry(
            // 탭 이름과 맞춘다(5차). '질문 게시판'은 위의 '게시판'과 겹쳐
            // 읽혔다.
            title: '질문',
            items: _questionItems(),
          ),
          CommunityMenuCategoryEntry(
            title: '투표',
            items: _voteItems(),
          ),
        ],
      ),
      CommunityMenuSectionEntry(
        title: '커뮤니티 설정',
        categories: [
          CommunityMenuCategoryEntry(
            title: null,
            items: const [
              // 알림 설정 화면을 만들어 다시 넣었다(5차, 사용자 요청). 전에는
              // 갈 화면이 없어 눌러도 아무 일이 없었다.
              CommunityMenuEntry(
                title: '알림 설정',
                iconKey: 'notifications',
                colorKey: menuColorSettings,
                routePath: AppRoutes.communityNotificationSettingsPath,
              ),
              CommunityMenuEntry(
                title: blockedUsersTitle,
                iconKey: 'shield',
                colorKey: menuColorSettings,
                routePath: AppRoutes.communityBlockedUsersPath,
              ),
            ],
          ),
        ],
      ),
    ];
  }

  List<CommunityMenuEntry> _boardItems() {
    return const [
      CommunityMenuEntry(
          title: '작성한 글',
          iconKey: 'article',
          colorKey: menuColorBoard,
          boardType: boardPostType,
          activityType: writtenActivity),
      CommunityMenuEntry(
          title: '작성한 댓글',
          iconKey: 'chat_bubble',
          colorKey: menuColorBoard,
          boardType: boardPostType,
          activityType: commentedActivity),
      CommunityMenuEntry(
          title: '공감한 글',
          iconKey: 'thumb_up',
          colorKey: menuColorBoard,
          boardType: boardPostType,
          activityType: likedActivity),
      CommunityMenuEntry(
          title: '좋아요한 댓글',
          iconKey: 'favorite',
          colorKey: menuColorBoard,
          boardType: boardPostType,
          activityType: likedCommentActivity),
      CommunityMenuEntry(
          title: '스크랩',
          iconKey: 'bookmark',
          colorKey: menuColorBoard,
          boardType: boardPostType,
          activityType: scrapedActivity),
    ];
  }

  List<CommunityMenuEntry> _questionItems() {
    return const [
      CommunityMenuEntry(
          title: '작성한 질문',
          iconKey: 'help',
          colorKey: menuColorQuestion,
          boardType: questionPostType,
          activityType: writtenActivity),
      CommunityMenuEntry(
          title: '작성한 답변',
          iconKey: 'forum',
          colorKey: menuColorQuestion,
          boardType: questionPostType,
          activityType: commentedActivity),
      // 내가 답변 아래에 단 답글이다. 예전 '답변에 달린 댓글'은 남이 내 답변에 단 댓글처럼
      // 읽혔다(5차). 질문 상세의 '답글 쓰기'와 같은 말.
      CommunityMenuEntry(
          title: '작성한 답글',
          iconKey: 'chat',
          colorKey: menuColorQuestion,
          boardType: questionPostType,
          activityType: commentedReplyActivity),
      CommunityMenuEntry(
          title: '공감한 질문',
          iconKey: 'thumb_up',
          colorKey: menuColorQuestion,
          boardType: questionPostType,
          activityType: likedActivity),
      CommunityMenuEntry(
          title: '좋아요한 답변·답글',
          iconKey: 'favorite',
          colorKey: menuColorQuestion,
          boardType: questionPostType,
          activityType: likedCommentActivity),
      CommunityMenuEntry(
          title: '스크랩',
          iconKey: 'bookmark',
          colorKey: menuColorQuestion,
          boardType: questionPostType,
          activityType: scrapedActivity),
    ];
  }

  List<CommunityMenuEntry> _voteItems() {
    return const [
      CommunityMenuEntry(
          title: '참여한 투표',
          iconKey: 'how_to_vote',
          colorKey: menuColorVote,
          boardType: votePostType,
          activityType: writtenActivity),
      CommunityMenuEntry(
          title: '게시한 투표',
          iconKey: 'campaign',
          colorKey: menuColorVote,
          boardType: votePostType,
          activityType: writtenPostedActivity),
      CommunityMenuEntry(
          title: '작성한 댓글',
          iconKey: 'chat',
          colorKey: menuColorVote,
          boardType: votePostType,
          activityType: commentedActivity),
      CommunityMenuEntry(
          title: '공감한 투표',
          iconKey: 'thumb_up',
          colorKey: menuColorVote,
          boardType: votePostType,
          activityType: likedActivity),
      CommunityMenuEntry(
          title: '좋아요한 댓글',
          iconKey: 'favorite',
          colorKey: menuColorVote,
          boardType: votePostType,
          activityType: likedCommentActivity),
      CommunityMenuEntry(
          title: '스크랩',
          iconKey: 'bookmark',
          colorKey: menuColorVote,
          boardType: votePostType,
          activityType: scrapedActivity),
    ];
  }
}

/// 내 활동 목록 화면 제목에 쓸 이름. 메뉴에서 누른 줄과 같은 이름을 돌려준다(5차).
/// 예전엔 활동 화면이 따로 이름을 지어 '작성한 질문'을 누르면 '작성한 질문/답변',
/// '작성한 답변'은 '작성한 댓글', 답글은 '활동'으로 나왔다. 메뉴에 없으면 null.
String? communityActivityTitle(String boardType, String activityType) {
  for (final section in const CommunityMenuSectionFactory().build()) {
    for (final category in section.categories) {
      for (final item in category.items) {
        if (item.boardType == boardType && item.activityType == activityType) {
          return item.title;
        }
      }
    }
  }
  return null;
}
