import 'package:meetly/core/core.dart';

import '../meeting_context.dart';

/// Overlapping avatars with a count for the rest.
class AvatarStack extends StatelessWidget {
  const AvatarStack({
    super.key,
    required this.ids,
    this.size = 28,
    this.limit = 4,
  });

  final List<String> ids;
  final double size;
  final int limit;

  @override
  Widget build(BuildContext context) {
    final shown = ids.take(limit).toList();
    final rest = ids.length - shown.length;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final id in shown)
          Align(
            widthFactor: 0.78,
            child: Container(
              padding: const EdgeInsets.all(1.5),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: context.colors.surfaceContainerLow,
              ),
              child: Avatar(context.personName(id), size: size),
            ),
          ),
        if (rest > 0)
          Padding(
            padding: const EdgeInsets.only(left: 10),
            child: Text('+$rest', style: context.text.labelMedium),
          ),
      ],
    );
  }
}

/// Selectable people as chips.
class PeoplePicker extends StatelessWidget {
  const PeoplePicker({
    super.key,
    required this.ids,
    required this.selected,
    required this.onToggle,
  });

  final List<String> ids;
  final Set<String> selected;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final id in ids)
        FilterChip(
          avatar: Avatar(context.personName(id), size: 24),
          label: Text(
            context.shortName(id),
            style: TextStyle(
              color: selected.contains(id)
                  ? context.colors.onPrimary
                  : context.colors.onSurface,
            ),
          ),
          selected: selected.contains(id),
          onSelected: (_) => onToggle(id),
        ),
    ],
  );
}
