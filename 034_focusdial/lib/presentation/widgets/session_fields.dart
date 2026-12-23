import 'package:focusdial/core/core.dart';

import '../../domain/focus.dart';
import 'visuals.dart';

/// Rating, distractions and note of a session, shared by the review sheet and
/// the session form.
class SessionFields extends StatelessWidget {
  const SessionFields({
    super.key,
    required this.rating,
    required this.distractions,
    required this.note,
    required this.onRating,
    required this.onDistractions,
  });

  final int rating;
  final List<DistractionReason> distractions;
  final TextEditingController note;
  final ValueChanged<int> onRating;
  final ValueChanged<List<DistractionReason>> onDistractions;

  static const _words = [
    'Not rated',
    'Scattered',
    'Restless',
    'Steady',
    'Focused',
    'In the zone',
  ];

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          Expanded(
            child: Text('How did it go?', style: context.text.titleSmall),
          ),
          Text(
            _words[rating],
            style: context.text.labelLarge?.copyWith(color: context.muted),
          ),
        ],
      ),
      const SizedBox(height: 10),
      Row(
        spacing: Gap.sm,
        children: [
          for (var i = 1; i <= 5; i++)
            Expanded(
              child: Semantics(
                button: true,
                selected: i == rating,
                label: _words[i],
                excludeSemantics: true,
                child: InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => onRating(i == rating ? 0 : i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: i <= rating
                          ? context.colors.primary.withValues(
                              alpha: 0.35 + 0.13 * i,
                            )
                          : context.colors.outlineVariant,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text('$i', style: context.text.titleMedium),
                  ),
                ),
              ),
            ),
        ],
      ),
      const FieldLabel('What pulled you away?'),
      Wrap(
        spacing: Gap.sm,
        runSpacing: Gap.sm,
        children: [
          for (final reason in DistractionReason.values)
            _ReasonChip(
              reason: reason,
              count: distractions.where((d) => d == reason).length,
              onAdd: () => onDistractions([...distractions, reason]),
              onClear: () => onDistractions([
                for (final d in distractions)
                  if (d != reason) d,
              ]),
            ),
        ],
      ),
      const SizedBox(height: 20),
      TextField(
        controller: note,
        minLines: 2,
        maxLines: 4,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(
          labelText: 'Note',
          hintText: 'Where to continue next time',
          alignLabelWithHint: true,
        ),
      ),
    ],
  );
}

/// Counts up on every tap; the cross clears it.
class _ReasonChip extends StatelessWidget {
  const _ReasonChip({
    required this.reason,
    required this.count,
    required this.onAdd,
    required this.onClear,
  });

  final DistractionReason reason;
  final int count;
  final VoidCallback onAdd;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final on = count > 0;
    final tone = on ? context.colors.onPrimary : context.colors.onSurface;
    return InputChip(
      avatar: Icon(reason.icon, size: 17, color: tone),
      label: Text(
        count > 1 ? '${reason.label} x$count' : reason.label,
        style: TextStyle(color: tone),
      ),
      selected: on,
      onPressed: onAdd,
      onDeleted: on ? onClear : null,
      deleteIconColor: tone,
      deleteButtonTooltipMessage: 'Clear ${reason.label}',
    );
  }
}
