import 'package:flutter/material.dart';

/// 홈 머리의 레벨 배지(사용자 요청 2026-12-02: "레벨 표시도 이쁘게").
///
/// 전에는 파란 글자 `Lv.2` 한 줄이었다. 이제 작은 별을 단 **알약 꼴 배지**다.
/// 경험치 막대(`xp_progress_bar.dart`)와 같은 색으로 번져서 둘이 한 묶음으로
/// 읽힌다.
///
/// 글자는 `Lv.$level` **한 덩어리**로 둔다 - 화면 읽기와 테스트가 그 글자로
/// 찾는다.
class LevelBadge extends StatelessWidget {
  const LevelBadge({super.key, required this.level, required this.color});

  final int level;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final light = Color.lerp(color, Colors.white, 0.3)!;
    return Container(
      key: const ValueKey('home-level-badge'),
      padding: const EdgeInsets.fromLTRB(8, 4, 11, 4),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [color, light]),
        borderRadius: BorderRadius.circular(999),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.3),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.star_rounded, size: 15, color: Colors.white),
          const SizedBox(width: 3),
          Text(
            'Lv.$level',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w800,
              height: 1.1,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}
