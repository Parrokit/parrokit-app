// 글의 공감·스크랩을 누를 때 하는 일(6차 반복 97).
//
// 세 화면이 같은 네 줄을 **여섯 벌** 들고 있었다.
//
//   final user = context.read<UserProvider>().currentUser;
//   if (user == null) { showToast(communityLoginRequiredText); return; }
//   provider.toggleLike(postId, user.id);
//
// 단추 모양은 화면마다 다르다(`BoardActionTile`·`_QuestionAction`·`VoteCard`).
// **모양은 건드리지 않고 손잡이만 모은다.**
//
// 로그인 가드가 왜 중요한지는 질문 화면 주석에 적혀 있었다 - 빈 uid로 부르면
// `users//likes` 경로가 되어 **예외가 났다**(5차). 지금은 셋 다 막고 있지만,
// 네 번째 화면이 생기면 또 잊을 자리다.

import 'package:flutter/material.dart';
import 'package:parrokit/core/shared/utils/show_toast.dart';
import 'package:parrokit/core/state/provider/user_provider.dart';
import 'package:parrokit/data/models/user.dart';
import 'package:parrokit/features/community/shell/presentation/providers/community_provider.dart';
import 'package:parrokit/features/community/shared/presentation/community_error_text.dart';
import 'package:provider/provider.dart';

/// 공감을 켜거나 끈다. 로그인하지 않았으면 **안내만 하고 돌아선다.**
void togglePostLike(BuildContext context, String postId) {
  final uid = _signedInUid(context);
  if (uid == null) return;
  context.read<CommunityProvider>().toggleLike(postId, uid);
}

/// 스크랩을 켜거나 끈다. 가드는 공감과 같다.
void togglePostScrap(BuildContext context, String postId) {
  final uid = _signedInUid(context);
  if (uid == null) return;
  context.read<CommunityProvider>().toggleScrap(postId, uid);
}

/// 로그인한 사람의 uid. 없으면 안내를 띄우고 null.
String? _signedInUid(BuildContext context) => signedInUserOrNotify(context)?.id;

/// 로그인한 사람. 없으면 '로그인하고 다시 해 주세요' 안내를 띄우고 null.
///
/// 공감·스크랩 말고도 글 화면 셋(댓글 보내기 셋, 투표 고르기)이 이 다섯
/// 줄을 손으로 적고 있었다(정리 잡 반복 311). 이름·사진까지 쓰는 자리가
/// 있어 uid가 아니라 사람을 돌려준다.
AppUser? signedInUserOrNotify(BuildContext context) {
  final user = context.read<UserProvider>().currentUser;
  if (user == null) {
    showToast(communityLoginRequiredText);
    return null;
  }
  return user;
}
