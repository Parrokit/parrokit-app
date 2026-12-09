import 'package:flutter/material.dart';

import 'package:parrokit/core/shared/theme/app_spacing.dart';
import 'package:parrokit/core/shared/theme/components/typography/app_texts_theme.dart';
import 'package:parrokit/core/shared/widgets/app_segmented_tabs.dart';
import 'package:parrokit/core/state/provider/theme_provider.dart';
import 'leading_icon.dart';

/// 설정의 글자 크기 고르기 줄(2026-12-09 사용자 요청). 테마 줄과 같은 모양이다.
class TextSizeTile extends StatelessWidget {
  const TextSizeTile({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final AppTextSize value;
  final ValueChanged<AppTextSize> onChanged;

  static const _sizes = [
    AppTextSize.system,
    AppTextSize.small,
    AppTextSize.normal,
    AppTextSize.large,
  ];
  static const _labels = ['시스템', '작게', '보통', '크게'];

  /// 네 칸이라 테마 줄(240)보다 조금 넓게 둔다.
  static const double _controlWidth = 280;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const LeadingIcon(icon: Icons.format_size),
        const SizedBox(width: AppSpacing.md),
        Text(
          '글자 크기',
          style: context.texts.bodyLarge.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(width: AppSpacing.md),
        // 고르개는 남은 자리를 받아 오른쪽에 붙고, 넓은 화면에서도 280을 넘지
        // 않는다. 좁은 폰에서 글자가 커지면 고르개가 줄어든다(칸 글자는
        // AppSegmentedTabs가 한 줄로 줄여 맞춘다).
        Expanded(
          child: Align(
            alignment: Alignment.centerRight,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _controlWidth),
              child: AppSegmentedTabs(
                selectedIndex: _sizes.indexOf(value),
                onChanged: (index) => onChanged(_sizes[index]),
                segments: [
                  for (final label in _labels) AppSegment(label: label),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
