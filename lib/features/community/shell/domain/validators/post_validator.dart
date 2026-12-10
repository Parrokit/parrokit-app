import 'package:parrokit/features/community/shared/presentation/write_blocked_reason.dart';

class PostValidator {
  static const int maxTags = 20;
  static const int maxTagLength = 10;

  /// 게시판 글에 넣을 수 있는 사진 수(정리 잡 반복 419).
  ///
  /// 전에는 글쓰기 화면에 `5`가 세 번(남은 칸 계산·안내 글·'사진 (n/5)')
  /// 따로 적혀 있었다. 하나만 바꾸면 보이는 한도와 실제 한도가 어긋난다.
  static const int maxBoardImages = 5;

  /// 목록에 보여 줄 요약의 길이(정리 잡 반복 123).
  ///
  /// **서버도 같은 값을 쓴다** — `functions/src/questionInput.ts`의
  /// `SNIPPET_LENGTH`. 서버가 만드는 질문(콜러블로 올린 것)과 앱이 만드는 글이
  /// **같은 길이로 잘려야** 목록에서 한쪽만 길게 보이지 않는다.
  static const int snippetMaxLength = 50;

  static void validateForCreate({
    required String title,
    required String content,
    required String category,
    required List<String> tags,
  }) {
    if (title.trim().isEmpty) {
      throw ArgumentError(writeNeedsTitleMessage);
    }
    if (content.trim().isEmpty) {
      throw ArgumentError(writeNeedsContentMessage);
    }
    if (category.trim().isEmpty) {
      throw ArgumentError(writeNeedsTopicMessage);
    }
    if (tags.length > maxTags) {
      throw ArgumentError(writeTooManyTagsMessage(maxTags));
    }
    if (tags.any((tag) => tag.length > maxTagLength)) {
      throw ArgumentError('태그는 $maxTagLength글자 이하로 적어 주세요.');
    }
  }

  /// 글 내용에서 목록에 보여 줄 요약을 만든다.
  ///
  /// 전에는 이 한 줄이 **글 쓰기·글 고치기·질문 쓰기 셋에 같게** 있었고
  /// 50도 세 번 손으로 적혀 있었다. 한 곳만 길이를 바꾸면 **그 길로 만든
  /// 글만 목록에서 다르게 잘린다.**
  ///
  /// 서버가 만드는 꼴과 같다(`questionInput.ts`) — 넘치면 자르고 `...`을
  /// 붙이고, 넘치지 않으면 그대로 둔다.
  static String postSnippet(String content) =>
      content.length > snippetMaxLength
          ? '${content.substring(0, snippetMaxLength)}...'
          : content;
}
