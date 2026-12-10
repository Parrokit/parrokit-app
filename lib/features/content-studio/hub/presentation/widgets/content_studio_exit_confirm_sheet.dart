import 'package:flutter/material.dart';
import 'package:parrokit/core/shared/widgets/leave_confirm_sheet.dart';

/// 콘텐츠 제작 탭에서 나갈지 묻는 바텀시트.
///
/// 시트 모양은 `showLeaveConfirmSheet` 한 곳에 있다(반복 106).
Future<bool?> showContentStudioExitConfirmSheet(BuildContext context) {
  return showLeaveConfirmSheet(
    context,
    title: '콘텐츠 제작에서 나갈까요?',
    body: '지금 나가면 이 탭에서 하던 작업은 이어서 볼 수 없어요.',
    stayLabel: '계속 보기',
  );
}
