import 'package:timesheet_pro/core/core.dart';

import '../../domain/time_entry.dart';

/// Day, start, end and length of an entry, kept consistent with each other.
class EntryTimeCard extends StatelessWidget {
  const EntryTimeCard({
    super.key,
    required this.start,
    required this.duration,
    required this.onStart,
    required this.onDuration,
  });

  final DateTime start;
  final Duration duration;
  final ValueChanged<DateTime> onStart;
  final ValueChanged<Duration> onDuration;

  Future<void> _pickDay(BuildContext context) async {
    final day = await showDatePicker(
      context: context,
      initialDate: start,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (day != null) {
      onStart(DateTime(day.year, day.month, day.day, start.hour, start.minute));
    }
  }

  Future<TimeOfDay?> _pickTime(BuildContext context, DateTime from) =>
      showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(from),
      );

  Future<void> _pickStart(BuildContext context) async {
    final t = await _pickTime(context, start);
    if (t != null) {
      onStart(DateTime(start.year, start.month, start.day, t.hour, t.minute));
    }
  }

  /// An end before the start means the next day.
  Future<void> _pickEnd(BuildContext context) async {
    final t = await _pickTime(context, start.add(duration));
    if (t == null) return;
    var end = DateTime(start.year, start.month, start.day, t.hour, t.minute);
    if (!end.isAfter(start)) end = end.add(const Duration(days: 1));
    onDuration(end.difference(start));
  }

  void _adjust(int minutes) {
    final next = duration + Duration(minutes: minutes);
    if (next >= const Duration(minutes: 1) && next <= const Duration(days: 1)) {
      onDuration(next);
    }
  }

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      children: [
        Text(
          formatHours(duration),
          style: context.text.displaySmall?.copyWith(
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: [
            for (final (label, minutes) in const [
              ('-15m', -15),
              ('-5m', -5),
              ('+5m', 5),
              ('+15m', 15),
              ('+1h', 60),
            ])
              ActionChip(label: Text(label), onPressed: () => _adjust(minutes)),
          ],
        ),
        const Divider(height: 28),
        Row(
          children: [
            for (final (label, value, action) in [
              ('Day', Fmt.weekday(start), () => _pickDay(context)),
              ('From', Fmt.time(start), () => _pickStart(context)),
              ('To', Fmt.time(start.add(duration)), () => _pickEnd(context)),
            ])
              Expanded(
                child: InkWell(
                  onTap: action,
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Column(
                      children: [
                        Text(
                          label,
                          style: context.text.bodySmall?.copyWith(
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          value,
                          maxLines: 1,
                          style: context.text.titleSmall?.copyWith(
                            color: context.colors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    ),
  );
}
