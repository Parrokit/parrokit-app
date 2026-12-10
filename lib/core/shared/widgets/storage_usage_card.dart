import 'package:flutter/material.dart';
import 'package:parrokit/core/shared/theme/app_radius.dart';

/// 저장 용량을 보여 주는 카드와 그 범례 알약(정리 잡 반복 107).
///
/// 전에는 이 둘이 **두 곳에 있었다** — 라이브러리 폴더 섹션
/// (`library_folder_section.dart`)과 설정의 원격 저장소 섹션
/// (`remote_storage_section.dart`). 범례 알약은 **글자까지 같았고**, 카드는
/// 설정 쪽이 라이브러리 쪽에 [action]과 [breakdown]만 더한 꼴이었다
/// (라이브러리 쪽은 `description`, 설정 쪽은 `subtitle`이라 이름만 달랐다).
///
/// 같은 카드가 두 벌이면 **한쪽의 테두리나 진행 막대를 다듬었을 때 다른 쪽은
/// 옛 모양으로 남는다.** 두 화면은 같은 것(저장 용량)을 보여 주므로 모양이
/// 갈리면 바로 눈에 띈다.

/// 저장 용량 한 줄을 그린다.
///
/// [progress]가 null이면 진행 막대를 그리지 않는다. [breakdown]은 범례
/// 알약처럼 아래에 흘려 놓을 것들, [action]은 그 밑에 왼쪽으로 붙이는 단추다.
Widget storageUsageCard(
  BuildContext context, {
  required IconData icon,
  required String title,
  required String subtitle,
  required String usageText,
  required Color color,
  double? progress,
  Widget? action,
  List<Widget> breakdown = const [],
}) {
  final cs = Theme.of(context).colorScheme;

  return Container(
    padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
    decoration: BoxDecoration(
      color: cs.surfaceContainerHighest.withValues(alpha: 0.45),
      borderRadius: BorderRadius.circular(AppRadius.lg),
      border: Border.all(
        color: cs.outlineVariant.withValues(alpha: 0.35),
      ),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: cs.onSurface,
                    ),
              ),
            ),
            Text(
              usageText,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: cs.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
        ),
        if (progress != null) ...[
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.full),
            child: LinearProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              minHeight: 10,
              backgroundColor: cs.surfaceContainerHigh,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ],
        const SizedBox(height: 8),
        Text(
          subtitle,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: cs.onSurfaceVariant,
              ),
        ),
        if (breakdown.isNotEmpty) ...[
          const SizedBox(height: 10),
          Wrap(spacing: 8, runSpacing: 8, children: breakdown),
        ],
        if (action != null) ...[
          const SizedBox(height: 4),
          Align(alignment: Alignment.centerLeft, child: action),
        ],
      ],
    ),
  );
}

/// 무엇이 어느 색인지 알려 주는 알약.
Widget storageLegendChip(
  BuildContext context, {
  required String label,
  required Color color,
}) {
  final cs = Theme.of(context).colorScheme;
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.16),
      borderRadius: BorderRadius.circular(AppRadius.full),
      border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.3)),
    ),
    child: Text(
      label,
      style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: cs.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
    ),
  );
}
