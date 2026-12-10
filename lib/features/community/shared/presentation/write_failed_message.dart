import 'package:flutter/material.dart';
import 'package:parrokit/core/state/provider/user_provider.dart';
import 'package:parrokit/data/models/user.dart';
import 'package:parrokit/features/community/shared/presentation/community_error_text.dart';
import 'package:provider/provider.dart';

/// 글을 올리지 못했을 때 띄우는 창.
///
/// 가벼운 안내(빠진 칸, 개수 한도)는 토스트로 충분하지만, '올리지 못했어요'와
/// '로그인하고 다시 해 주세요.'는 누른 일이 실패했다는 뜻이다. 2.5초 토스트를
/// 놓치면 글이 올라간 줄 알고 화면을 닫게 된다. 그래서 이것만 창으로 띄운다.
Future<void> showWriteFailedMessage(BuildContext context, String message) {
  return showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      key: const ValueKey('write-failed-dialog'),
      content: Text(message),
      actions: [
        TextButton(
          key: const ValueKey('write-failed-ok'),
          onPressed: () => Navigator.pop(context),
          child: const Text('확인'),
        ),
      ],
    ),
  );
}

/// 글을 올릴 사람. 로그인하지 않았으면 **창으로** 알리고 null.
///
/// 글쓰기 셋(게시판·질문·투표)이 이 다섯 줄을 손으로 적고 있었다(정리 잡
/// 반복 359).
///
/// 사람을 읽고, 없으면 창을 띄우고 돌아서는 줄이다.
///
/// 공감·댓글의 `signedInUserOrNotify`(post_action_taps.dart)와 같은 가드지만
/// 거기는 토스트고 여기는 창이다. 올리려고 누른 일이 안 됐다는 뜻이라, 2.5초
/// 토스트로 지나가면 안 된다(위 [showWriteFailedMessage]의 까닭).
AppUser? writerOrExplain(BuildContext context) {
  final user = context.read<UserProvider>().currentUser;
  if (user == null) {
    showWriteFailedMessage(context, communityLoginRequiredText);
    return null;
  }
  return user;
}
