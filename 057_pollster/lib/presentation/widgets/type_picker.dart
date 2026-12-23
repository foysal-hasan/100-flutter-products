import 'package:pollster/core/core.dart';

import '../../domain/poll.dart';

/// Three equal tiles, one per kind of poll.
class TypePicker extends StatelessWidget {
  const TypePicker({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final PollType selected;
  final ValueChanged<PollType> onSelected;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Gap.sm,
      children: [
        for (final type in PollType.values)
          Expanded(
            child: Material(
              color: type == selected
                  ? context.colors.primary.withValues(alpha: 0.12)
                  : context.colors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  width: type == selected ? 2 : 1,
                  color: type == selected
                      ? context.colors.primary
                      : context.colors.outlineVariant,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => onSelected(type),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        type.icon,
                        color: type == selected
                            ? context.colors.primary
                            : context.colors.onSurfaceVariant,
                      ),
                      const SizedBox(height: Gap.sm),
                      Text(type.label, style: context.text.titleSmall),
                      Text(
                        type.hint,
                        style: context.text.bodySmall?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}
