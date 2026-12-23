import 'package:petpals/core/core.dart';

/// Visiting times grouped by day. Pops with the chosen one.
class VisitPicker extends StatelessWidget {
  const VisitPicker({super.key, required this.slots, this.current});

  final List<DateTime> slots;
  final DateTime? current;

  @override
  Widget build(BuildContext context) {
    final days = <DateTime, List<DateTime>>{};
    for (final slot in slots) {
      (days[slot.dateOnly] ??= []).add(slot);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('When can you come?', style: context.text.headlineSmall),
        const SizedBox(height: Gap.xs),
        const Text('Plan about an hour. Bring everyone who lives with you.'),
        for (final MapEntry(key: day, value: times) in days.entries) ...[
          const SizedBox(height: Gap.lg),
          Text(
            Fmt.pattern('EEEE, d MMMM', day),
            style: context.text.titleSmall,
          ),
          const SizedBox(height: Gap.sm),
          Row(
            spacing: Gap.sm,
            children: [
              for (final time in times)
                Expanded(
                  child: time == current
                      ? FilledButton(
                          onPressed: () => context.pop(time),
                          child: Text(Fmt.time(time)),
                        )
                      : OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            padding: EdgeInsets.zero,
                          ),
                          onPressed: () => context.pop(time),
                          child: Text(Fmt.time(time)),
                        ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}
