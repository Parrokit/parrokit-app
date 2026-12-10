import 'package:flutter/material.dart';

/// 홈 머리의 경험치 막대(사용자 요청 2026-12-01: "이쁘게").
///
/// 전에는 5px짜리 `LinearProgressIndicator` 한 줄이라 거의 안 보였고, XP를
/// 받아도 막대가 **툭** 바뀌었다. 이제
/// - 굵고 끝이 둥근 알약 꼴이다
/// - 채운 쪽은 [color]에서 조금 밝은 쪽으로 번지고, 위쪽에 옅은 윤이 돈다
/// - 값이 바뀌면 **차오르듯이** 움직인다(받은 XP가 눈에 들어온다)
/// - 조금이라도 찼으면 최소 굵기만큼은 보인다(1 XP가 0처럼 보이지 않게)
class XpProgressBar extends StatelessWidget {
  const XpProgressBar({
    super.key,
    required this.value,
    required this.color,
    required this.track,
    this.height = 12,
    this.label,
  });

  /// 누르면 작게 뜨는 말풍선 글(예: `13 / 25 XP`). 없으면 말풍선을 안 단다.
  ///
  /// 전에는 막대 아래에 늘 적혀 있었다. 숫자는 궁금할 때만 보면 되므로
  /// 막대를 누르면 잠깐 뜨게 했다(사용자 요청 2026-12-02).
  final String? label;

  /// 말풍선이 떠 있는 시간.
  static const Duration labelDuration = Duration(milliseconds: 1600);

  /// 0~1. 범위를 벗어나면 잘라 쓴다.
  final double value;

  /// 채운 쪽 색.
  final Color color;

  /// 빈 쪽 색.
  final Color track;

  final double height;

  /// 값이 바뀔 때 차오르는 시간.
  static const Duration fillDuration = Duration(milliseconds: 700);

  @override
  Widget build(BuildContext context) {
    final target = value.isNaN ? 0.0 : value.clamp(0.0, 1.0);
    final radius = BorderRadius.circular(height / 2);
    final light = Color.lerp(color, Colors.white, 0.35)!;

    final bar = Semantics(
      label: '경험치',
      value: '${(target * 100).round()}%',
      child: Container(
        key: const ValueKey('home-xp-bar'),
        height: height,
        decoration: BoxDecoration(color: track, borderRadius: radius),
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: target),
          duration: fillDuration,
          curve: Curves.easeOutCubic,
          builder: (context, shown, _) => LayoutBuilder(
            builder: (context, constraints) {
              if (shown <= 0) return const SizedBox.shrink();
              // 조금이라도 찼으면 알약 한 알만큼은 보인다.
              final width = (constraints.maxWidth * shown)
                  .clamp(height, constraints.maxWidth);
              return Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  key: const ValueKey('home-xp-fill'),
                  width: width,
                  decoration: BoxDecoration(
                    borderRadius: radius,
                    gradient: LinearGradient(colors: [color, light]),
                    boxShadow: [
                      BoxShadow(
                        color: color.withValues(alpha: 0.35),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  // 위쪽 절반에 옅은 윤.
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: FractionallySizedBox(
                      heightFactor: 0.45,
                      widthFactor: 1,
                      child: Container(
                        margin: EdgeInsets.symmetric(horizontal: height / 3),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.28),
                          borderRadius: radius,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );

    final text = label;
    if (text == null) return bar;
    // 막대가 얇아 누르기 어렵다. 위아래로 눌리는 자리를 넓힌다.
    return Tooltip(
      key: const ValueKey('home-xp-tooltip'),
      message: text,
      triggerMode: TooltipTriggerMode.tap,
      showDuration: labelDuration,
      preferBelow: true,
      verticalOffset: 14,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      textStyle: const TextStyle(
          color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600),
      decoration: BoxDecoration(
        color: const Color(0xE6222B3A),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: bar,
      ),
    );
  }
}
