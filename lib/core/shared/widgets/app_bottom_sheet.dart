// 앱에서 쓰는 바텀시트 하나로 모은 것.
//
// 전에는 화면마다 showModalBottomSheet를 직접 불러서 모양이 조금씩 달랐다.
// 어떤 시트는 뒤에 어두운 막이 있고 어떤 시트는 없었고, 아래 탭 바와 겹쳐서
// 마지막 줄이 탭 바에 가렸다(5차, 사용자 의견).
//
// 여기서 한 번에 정한다:
// - 뒤에 어두운 막을 두지 않는다. 대신 테두리와 그림자로 떠 있는 것을 보인다.
// - 아래 탭 바 위에 뜬다. 탭 바가 없는 화면에서는 안전 영역만 띄운다.
// - 손잡이, 모서리, 최대 너비, 키보드 피하기를 같게 한다.

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:parrokit/core/app/router/app_shell.dart';
import 'package:parrokit/core/shared/theme/app_radius.dart';

/// 시트를 가운데 카드로 띄우는 화면의 가장 짧은 변(논리 픽셀). 아이패드
/// 미니(744)부터이고, 아이폰과 좁게 나눠 띄운 창은 아니다.
const double centeredSheetMinShortestSide = 700;

/// 가운데 카드의 폭. 아이폰 화면보다 조금 넓다.
const double centeredSheetWidth = 560;

/// 시트를 바닥이 아니라 화면 가운데 카드로 띄울 화면인지(2026-12-09, 사용자
/// 요청). 아이패드에서 바닥 시트는 넓은 화면 아래쪽에 좁은 기둥처럼 붙어서
/// 어색했다. 아이패드 기본 앱들이 시트를 가운데 카드로 띄우는 것과 같게 한다.
bool usesCenteredSheet(Size screen) =>
    screen.shortestSide >= centeredSheetMinShortestSide;

/// 지금 떠 있는 공통 바텀시트의 수. 0보다 크면 셸이 아래 탭 바를 숨긴다.
///
/// 아래 탭 바는 Flutter 위젯이 아니라 UiKitView로 띄운 iOS UITabBar다.
/// 그 네이티브 뷰는 자기 프레임 바깥 위쪽으로 그림자를 드리우는데, 그 영역은
/// Flutter가 시트를 올려 그리는 오버레이가 덮지 않아서 시트 위로 희미한
/// 가로 띠로 비쳤다(5차, 사용자가 여러 번 지적). 시트가 떠 있는 동안에는
/// 어차피 탭 바가 가려지므로 숨겨 둔다.
final ValueNotifier<int> openAppSheetCount = ValueNotifier<int>(0);

/// 공통 시트를 쓰지 않고 showModalBottomSheet를 직접 부르는 곳에서도
/// 탭 바 숨김만 같이 쓰려고 열어 둔다. [show]가 끝나면 다시 보인다.
Future<T?> withNavBarHiddenForSheet<T>(Future<T?> Function() show) {
  openAppSheetCount.value++;
  return show().whenComplete(() => openAppSheetCount.value--);
}

/// 지금 화면에 아래 탭 바가 있는지. 라우터 밖(테스트 등)에서는 없다고 본다.
bool _hasNavBar(BuildContext context) {
  try {
    return !appShellHidesNavBar(GoRouterState.of(context).uri.toString());
  } catch (_) {
    return false;
  }
}

/// 앱 공통 바텀시트. [builder]가 그린 내용만 넣으면 된다.
///
/// [fullHeight]를 켜면 화면 높이만큼 늘어날 수 있다(긴 목록·입력 폼).
/// [dismissible]을 끄면 바깥을 눌러도 닫히지 않는다.
/// [rootNavigator]를 켜면 화면 안에 내비게이터를 따로 둔 곳에서도 맨 위에 뜬다.
/// 그 화면에서 진행 창 같은 것을 루트에 띄우고 닫는다면 켜야 순서가 맞는다.
Future<T?> showAppSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool fullHeight = true,
  bool dismissible = true,
  bool? rootNavigator,
}) {
  final hasNavBar = _hasNavBar(context);
  openAppSheetCount.value++;
  if (usesCenteredSheet(MediaQuery.sizeOf(context))) {
    return showDialog<T>(
      context: context,
      useRootNavigator: rootNavigator ?? hasNavBar,
      barrierDismissible: dismissible,
      builder: (context) =>
          _CenteredSheet(fullHeight: fullHeight, builder: builder),
    ).whenComplete(() => openAppSheetCount.value--);
  }
  return showModalBottomSheet<T>(
    context: context,
    // 탭 바는 셸의 Scaffold가 그리므로 그 위에 뜨려면 루트 내비게이터가 필요하다.
    // 탭 바가 없는 화면(과 라우터 밖)에서는 그 화면의 내비게이터에 그대로 띄운다.
    // 전에 늘 루트로 띄웠더니 화면 안에 내비게이터를 따로 둔 곳에서 시트가
    // 그 화면 밖으로 빠져나갔다.
    useRootNavigator: rootNavigator ?? hasNavBar,
    isScrollControlled: fullHeight,
    isDismissible: dismissible,
    enableDrag: dismissible,
    // 화면을 거의 채우는 시트는 위가 상태 표시줄·노치에 가린다. 예전에는
    // 시트마다 useSafeArea를 켰는데, 공통으로 모으며 빠뜨려 문장 상세 위쪽
    // 칩과 아이콘이 시계에 가렸다(5차).
    useSafeArea: true,
    // 면·모서리·손잡이는 테마(app_bottom_sheet_theme.dart)가 그린다. 한때
    // 여기서 한 겹을 더 그렸는데, 시트 안쪽이 이미 자기 흰 판과 손잡이를
    // 그리는 곳이 있어 두 겹이 되면서 경계가 희미한 선으로 보였다
    // (5차, 사용자 의견).
    builder: builder,
  ).whenComplete(() => openAppSheetCount.value--);
}

/// 음수인 쪽을 0으로 바꾼 여백. 아이패드에서 화면 키보드를 켰다 끄면 키보드
/// 높이가 음수로 올 때가 있어 앱 뿌리(app.dart)에서 이것으로 거른다.
EdgeInsets nonNegativeInsets(EdgeInsets insets) => EdgeInsets.fromLTRB(
      insets.left < 0 ? 0 : insets.left,
      insets.top < 0 ? 0 : insets.top,
      insets.right < 0 ? 0 : insets.right,
      insets.bottom < 0 ? 0 : insets.bottom,
    );

/// 넓은 화면에서 시트 내용을 담는 가운데 카드.
///
/// 내용은 바닥 시트일 때와 같은 위젯이다. 바닥 시트용으로 짠 것이라 스스로
/// 키보드 높이만큼 아래를 띄우고 안전 영역을 피하는데, 카드 안에서는 그 값들이
/// 0으로 보여서 두 번 띄우지 않는다 - 키보드는 [Dialog]가, 안전 영역은
/// showDialog가 이미 피해 주고 안쪽에는 지운 값을 내려보낸다.
class _CenteredSheet extends StatelessWidget {
  const _CenteredSheet({required this.fullHeight, required this.builder});

  final bool fullHeight;
  final WidgetBuilder builder;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final screen = MediaQuery.sizeOf(context);
    const inset = EdgeInsets.symmetric(horizontal: 40, vertical: 32);
    final width = math.min(centeredSheetWidth, screen.width - inset.horizontal);
    return Dialog(
      insetPadding: inset,
      backgroundColor: theme.bottomSheetTheme.modalBackgroundColor ??
          theme.colorScheme.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: width,
          maxWidth: width,
          // 바닥 시트일 때 낮게 뜨던 것은 카드에서도 낮게 둔다.
          maxHeight: fullHeight ? double.infinity : screen.height * 9 / 16,
        ),
        // 바닥 시트에서 손잡이가 차지하던 자리만큼 위를 띄운다.
        child: Padding(
          padding: const EdgeInsets.only(top: 20),
          child: Builder(builder: builder),
        ),
      ),
    );
  }
}
