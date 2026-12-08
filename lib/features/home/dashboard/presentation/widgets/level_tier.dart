import 'package:flutter/material.dart';

import 'package:parrokit/core/content/speaking_xp.dart';

/// 레벨 구간. 10레벨마다 배지 색이 바뀐다(사용자 요청 2026-12-02).
///
/// 숫자(누적 XP)는 여기 적지 않는다. 도움말 표는 [cumulativeXpFor]로 그때그때
/// 계산한다 - 손으로 적으면 XP 곡선을 바꿀 때 어긋난다(예전 도움말이 그랬다).
@immutable
class LevelTier {
  const LevelTier({
    required this.name,
    required this.from,
    required this.to,
    this.colors,
  });

  final String name;

  /// 이 구간의 첫 레벨과 끝 레벨(둘 다 포함).
  final int from;
  final int to;

  /// 배지 바탕 그라데이션(왼쪽 → 오른쪽). null이면 화면의 기본색을 쓴다
  /// (지금은 모든 구간이 제 색을 갖는다 - 새 구간을 넣을 때의 기본값).
  final (Color, Color)? colors;

  bool contains(int level) => level >= from && level <= to;

  /// 'Lv.10–19'. 마지막 구간은 최고 레벨까지('Lv.40–50').
  String get rangeLabel => from == to ? 'Lv.$from' : 'Lv.$from–$to';
}

/// 아래에서 위로. 마지막 구간의 끝이 [maxParrotLevel]이다.
const List<LevelTier> levelTiers = [
  // 새싹은 새싹 색(사용자 요청 2026-12-02: "새싹은 새싹 색깔로"). 전에는 화면
  // 기본색을 그대로 썼다.
  LevelTier(
      name: '새싹',
      from: 1,
      to: 9,
      colors: (Color(0xFF3FA34D), Color(0xFF8CCF6E))),
  LevelTier(
      name: '브론즈',
      from: 10,
      to: 19,
      colors: (Color(0xFFB0683A), Color(0xFFD9955E))),
  LevelTier(
      name: '실버',
      from: 20,
      to: 29,
      colors: (Color(0xFF7D8896), Color(0xFFB4BDC8))),
  LevelTier(
      name: '골드',
      from: 30,
      to: 39,
      colors: (Color(0xFFD08A00), Color(0xFFF2BE3C))),
  LevelTier(
      name: '다이아',
      from: 40,
      to: maxParrotLevel,
      colors: (Color(0xFF3E8EEA), Color(0xFF9B6CF2))),
];

/// [level]이 속한 구간. 범위 밖이면 가까운 끝 구간.
LevelTier levelTierFor(int level) {
  for (final tier in levelTiers) {
    if (tier.contains(level)) return tier;
  }
  return level < levelTiers.first.from ? levelTiers.first : levelTiers.last;
}
