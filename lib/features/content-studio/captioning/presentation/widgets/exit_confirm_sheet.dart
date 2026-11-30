import 'package:flutter/material.dart';
import 'package:parrokit/core/shared/widgets/leave_confirm_sheet.dart';

/// 자막 편집을 그만둘지 묻는 바텀시트.
///
/// true를 돌려주면 나가기, false면 계속 편집.
///
/// 시트 모양은 `showLeaveConfirmSheet` 한 곳에 있다(반복 106). 전에는 이
/// 40줄이 콘텐츠 제작 탭 쪽에도 똑같이 있었고, 다른 것은 글귀 셋뿐이었다.
Future<bool?> showExitConfirmSheet(BuildContext context) {
  return showLeaveConfirmSheet(
    context,
    // 다른 나가기 확인(문장 추가·글쓰기)과 같은 말투로(5차).
    title: '편집을 그만둘까요?',
    body: '지금 나가면 적은 내용이 모두 사라져요.',
    stayLabel: '계속 편집',
  );
}
