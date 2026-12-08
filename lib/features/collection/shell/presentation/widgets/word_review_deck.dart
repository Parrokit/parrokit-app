import 'package:flutter/material.dart';
import 'package:parrokit/core/shared/theme/app_radius.dart';

/// 오늘 다시 볼 단어를 **쌓아서** 보여 주는 작은 덱(사용자 요청).
///
/// 전에는 보관함 단어 탭 안의 한 줄('오늘 다시 볼 단어 N개')뿐이어서, 그 탭에
/// 들어가야 보였다. 홈에 떠 있으면 눈에 걸리고, 쌓인 것을 덜어내고 싶어진다.
///
/// 개수는 **숫자와 두께**로 함께 말한다. 많을수록 뒤에 깔린 장이 늘어난다
/// (최대 셋 — 그보다 쌓으면 그냥 지저분하다).
class WordReviewDeck extends StatelessWidget {
  const WordReviewDeck({
    super.key,
    required this.count,
    required this.onTap,
    this.noun = '단어',
    this.deckKey = const ValueKey('word-review-deck'),
  });

  /// 화면 읽기에 쓰는 이름('오늘 다시 볼 단어 N개'). 문장 탭은 '문장'(2026-12-02).
  final String noun;

  /// 누를 자리의 키. 단어·문장 덱이 서로 다른 키를 쓴다.
  final Key deckKey;

  /// 오늘 다시 볼 단어 수. 0이면 아무것도 그리지 않는다.
  final int count;

  final VoidCallback onTap;

  /// 맨 위 장의 크기. 자리 계산(아래 단추를 얼마나 밀지)에 쓴다.
  static const double cardWidth = 58;
  static const double cardHeight = 62;

  /// 덱이 차지하는 높이. 뒤에 깔린 장이 아래로 조금 더 삐져나온다.
  static const double height = cardHeight + 8;

  @override
  Widget build(BuildContext context) {
    if (count <= 0) return const SizedBox.shrink();
    final colors = Theme.of(context).colorScheme;
    // 뒤에 깔릴 장 수. 한 장뿐이면 쌓이지 않는다.
    final behind = count >= 6 ? 2 : (count >= 2 ? 1 : 0);

    Widget card({
      required Color color,
      required double dx,
      required double dy,
      required double turns,
      Widget? child,
    }) =>
        Transform.translate(
          offset: Offset(dx, dy),
          child: Transform.rotate(
            angle: turns,
            child: Container(
              width: cardWidth,
              height: cardHeight,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(color: colors.outlineVariant, width: 0.5),
                boxShadow: const [
                  BoxShadow(
                      color: Color(0x1A000000), blurRadius: 6, offset: Offset(0, 2)),
                ],
              ),
              child: child,
            ),
          ),
        );

    return Semantics(
      button: true,
      label: '오늘 다시 볼 $noun $count개',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: deckKey,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          onTap: onTap,
          child: SizedBox(
            width: cardWidth + 10,
            height: height,
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (behind >= 2)
                  card(
                      color: colors.surfaceContainerHighest,
                      dx: -5,
                      dy: 6,
                      turns: -0.10),
                if (behind >= 1)
                  card(
                      color: colors.surfaceContainerHigh,
                      dx: 4,
                      dy: 3,
                      turns: 0.06),
                card(
                  color: colors.surface,
                  dx: 0,
                  dy: 0,
                  turns: 0,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('$count',
                          style: TextStyle(
                              fontSize: 22,
                              height: 1.1,
                              fontWeight: FontWeight.w600,
                              color: colors.primary)),
                      // 문장 탭 덱에도 '단어'라고 적혀 있었다(2026-12-03 사용자
                      // 지적). 화면 읽기 이름과 같은 [noun]을 쓴다.
                      Text(noun,
                          style: TextStyle(
                              fontSize: 11,
                              color: colors.onSurfaceVariant)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
