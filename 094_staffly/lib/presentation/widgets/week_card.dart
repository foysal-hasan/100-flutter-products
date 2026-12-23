import 'package:staffly/core/core.dart';

import '../../domain/time_entry.dart';
import 'blocks.dart';

class WeekCard extends StatelessWidget {
  const WeekCard({
    super.key,
    required this.summary,
    required this.monday,
    required this.isCurrent,
  });

  final WeekSummary summary;
  final DateTime monday;
  final bool isCurrent;

  @override
  Widget build(BuildContext context) {
    final difference = summary.difference;
    final over = !difference.isNegative;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      formatHours(summary.total),
                      style: context.text.headlineMedium,
                    ),
                    Muted('of ${formatHours(summary.target)} expected'),
                  ],
                ),
              ),
              Text(
                isCurrent && !over
                    ? '${formatHours(difference.abs())} to go'
                    : '${formatHours(difference, signed: true)} ${over ? 'over' : 'short'}',
                style: context.text.titleSmall?.copyWith(
                  color: over
                      ? const Color(0xFF059669)
                      : isCurrent
                      ? context.colors.onSurfaceVariant
                      : const Color(0xFFD97706),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          BarChart(
            height: 130,
            highlight: isCurrent ? DateTime.now().weekday - 1 : null,
            format: (minutes) => minutes == 0
                ? ''
                : formatHours(Duration(minutes: minutes.round())),
            points: [
              for (final (i, d) in summary.days.indexed)
                ChartPoint(
                  Fmt.pattern(
                    'EEE',
                    DateTime(monday.year, monday.month, monday.day + i),
                  ),
                  d.inMinutes.toDouble(),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class TimeTile extends StatelessWidget {
  const TimeTile(this.entry, {super.key, this.onTap});

  final TimeEntry entry;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final end = entry.end;
    return InfoTile(
      onTap: onTap,
      leading: IconTile(
        entry.remote ? Icons.home_work_outlined : Icons.apartment_rounded,
        color: entry.remote ? const Color(0xFF2563EB) : null,
      ),
      title:
          '${Fmt.weekday(entry.start)}, ${Fmt.time(entry.start)} – ${end == null ? 'now' : Fmt.time(end)}',
      subtitle: [
        entry.remote ? 'Remote' : 'Office',
        if (entry.breakMinutes > 0) '${entry.breakMinutes} min break',
        if (entry.note.isNotEmpty) entry.note,
      ].join(' · '),
      trailing: Text(
        formatHours(entry.worked(DateTime.now())),
        style: context.text.titleSmall,
      ),
    );
  }
}
