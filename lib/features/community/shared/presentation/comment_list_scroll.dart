import 'package:flutter/widgets.dart';

/// 댓글을 쓴 뒤 목록을 **맨 아래로** 내리는 몫(정리 잡 반복 111).
///
/// 전에는 이 열다섯 줄이 **게시판·질문·투표 셋에 글자까지 같게** 있었다.
/// 셋 중 하나만 고치면 **그 화면만 안 내려간다** — 방금 쓴 댓글이 접힌 채로
/// 남아 사람은 글이 올라갔는지 알 수 없다.
///
/// 내리는 일은 **다음 프레임**에 한다. 댓글이 목록에 붙기 전에 내리면
/// `maxScrollExtent`가 옛 길이라 끝까지 안 간다.
mixin CommentListScroll<T extends StatefulWidget> on State<T> {
  /// 댓글 목록의 스크롤. 화면이 `build`에서 그대로 쓴다.
  final ScrollController scrollController = ScrollController();

  /// 애니메이션 길이. 두 화면이 서로 다른 속도로 움직이면 눈에 띈다.
  static const Duration scrollDuration = Duration(milliseconds: 240);

  /// 목록을 맨 아래로 내린다.
  ///
  /// [animated]가 false면 바로 뛴다(처음 열 때처럼 움직임이 거추장스러운 때).
  void scrollToBottom({bool animated = true}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // 화면이 사라졌거나 아직 붙지 않았으면 아무것도 하지 않는다. 사라진
      // 뒤에 건드리면 '버린 ScrollController를 썼다'로 터진다.
      if (!mounted || !scrollController.hasClients) return;
      final target = scrollController.position.maxScrollExtent;
      if (animated) {
        scrollController.animateTo(
          target,
          duration: scrollDuration,
          curve: Curves.easeOut,
        );
      } else {
        scrollController.jumpTo(target);
      }
    });
  }

  /// 떠날 때 스크롤을 버린다.
  ///
  /// `dispose`를 가로채지 않고 부르는 쪽이 짚어 부른다 — 세 화면의 `dispose`는
  /// 버리는 차례가 저마다 있다(반복 105와 같은 까닭).
  void disposeScroll() {
    scrollController.dispose();
  }
}
