import 'package:flutter/material.dart';
import 'package:parrokit/core/shared/theme/app_radius.dart';
import 'package:parrokit/core/shared/theme/app_spacing.dart';
import 'package:parrokit/core/shared/theme/app_tokens.dart';

/// 제작 화면의 '고르기' 창. 제목 아래 줄을 누르면 그것을 고르고 닫힌다.
///
/// Gemini 모델·ElevenLabs 모델·Gemini 목소리 창이 제목·목록·색만 다른 같은
/// 아흔 줄을 저마다 적고 있었다(정리 잡 반복 381). 모델에 따라 패롯이 다르게
/// 드는 자리라, 한 창만 고치면 나머지에서 누른 것과 고른 것이 어긋난다.
class StudioChoiceSheet<T> extends StatelessWidget {
  const StudioChoiceSheet({
    super.key,
    required this.title,
    required this.items,
    required this.nameOf,
    required this.descriptionOf,
    required this.isSelected,
    required this.accent,
    required this.onPick,
  });

  final String title;
  final List<T> items;
  final String Function(T item) nameOf;
  final String Function(T item) descriptionOf;

  /// 그 줄이 지금 고른 것인가. [index]는 목록에서의 자리다(아무것도 안 골랐을
  /// 때 첫 줄을 고른 것으로 보는 창이 있다).
  final bool Function(T item, int index) isSelected;

  /// 고른 줄의 글자와 체크의 색.
  final Color accent;

  /// 줄을 눌렀을 때. 창은 여기서 닫는다.
  final ValueChanged<T> onPick;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
      decoration: BoxDecoration(
        color: context.tokens.surface,
        borderRadius:
            const BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: AppSpacing.sm),
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: context.tokens.disabled,
                borderRadius: BorderRadius.circular(AppRadius.track),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                final selected = isSelected(item, index);

                return ListTile(
                  title: Text(
                    nameOf(item),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight:
                          selected ? FontWeight.bold : FontWeight.normal,
                      color: selected ? accent : null,
                    ),
                  ),
                  subtitle: Text(
                    descriptionOf(item),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: context.tokens.textSecondary,
                    ),
                  ),
                  trailing: selected
                      ? Icon(Icons.check_circle_rounded, color: accent)
                      : null,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  onTap: () {
                    onPick(item);
                    Navigator.pop(context);
                  },
                );
              },
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
        ],
      ),
    );
  }
}
