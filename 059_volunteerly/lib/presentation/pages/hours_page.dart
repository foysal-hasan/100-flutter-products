import 'package:volunteerly/core/core.dart';

import '../../domain/commitment.dart';
import '../../domain/impact.dart';
import '../../domain/opportunity.dart';
import 'certificate_page.dart';
import 'log_hours_page.dart';
import 'shift_page.dart';

/// Every hour given, with the year at a glance.
class HoursPage extends StatefulWidget {
  const HoursPage({super.key});

  @override
  State<HoursPage> createState() => _HoursPageState();
}

class _HoursPageState extends State<HoursPage> {
  Cause? _cause;
  late int _year = DateTime.now().year;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Your hours'),
      actions: [
        IconButton(
          tooltip: 'Certificate',
          onPressed: () => context.push<void>(const CertificatePage()),
          icon: const Icon(Icons.verified_outlined),
        ),
        const SizedBox(width: Gap.sm),
      ],
    ),
    floatingActionButton: FloatingActionButton.extended(
      heroTag: 'log',
      onPressed: () => context.push<void>(const LogHoursPage()),
      icon: const Icon(Icons.more_time_rounded),
      label: const Text('Log hours'),
    ),
    body: CollectionView<Commitment>(
      builder: (context, items) {
        final now = DateTime.now();
        final years = {
          now.year,
          for (final c in items)
            if (c.isDone) c.start.year,
        }.toList()..sort((a, b) => b.compareTo(a));
        final done =
            items
                .where(
                  (c) =>
                      c.isDone &&
                      c.start.year == _year &&
                      (_cause == null || c.cause == _cause),
                )
                .toList()
              ..sort((a, b) => b.start.compareTo(a.start));
        final months = hoursByMonth(done, _year);
        final byCause = hoursByCause(items.where((c) => c.start.year == _year));
        final kept = reliability(items);
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 96),
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${hoursText(totalHours(done))} hours',
                        style: context.text.headlineMedium,
                      ),
                      Text(
                        kept == null
                            ? '${done.length} entries'
                            : '${done.length} entries, ${Fmt.percent(kept)} of booked shifts kept',
                        style: context.text.bodyMedium?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                if (years.length > 1)
                  DropdownButton<int>(
                    value: _year,
                    underline: const SizedBox.shrink(),
                    items: [
                      for (final y in years)
                        DropdownMenuItem(value: y, child: Text('$y')),
                    ],
                    onChanged: (y) => setState(() => _year = y ?? _year),
                  ),
              ],
            ),
            const SizedBox(height: Gap.lg),
            AppCard(
              child: BarChart(
                height: 140,
                highlight: _year == now.year ? now.month - 1 : null,
                color: _cause?.color,
                format: (v) => v == 0 ? '' : hoursText(v),
                points: [
                  for (final (i, h) in months.indexed)
                    ChartPoint(
                      Fmt.pattern(
                        'MMM',
                        DateTime(_year, i + 1),
                      ).substring(0, 1),
                      h,
                    ),
                ],
              ),
            ),
            const SizedBox(height: Gap.lg),
            ChoiceChips<Cause?>(
              values: [
                null,
                for (final e in byCause.entries)
                  if (e.value > 0) e.key,
              ],
              selected: _cause,
              labelOf: (c) =>
                  c == null ? 'All' : '${c.label} ${hoursText(byCause[c]!)}',
              onSelected: (c) => setState(() => _cause = c),
            ),
            const SizedBox(height: Gap.sm),
            if (done.isEmpty)
              const EmptyState(
                icon: Icons.hourglass_empty_rounded,
                title: 'Nothing here yet',
                message: 'Finished shifts and hours you log appear here.',
              ),
            for (final c in done) _HoursRow(c, now: now),
          ],
        );
      },
    ),
  );
}

class _HoursRow extends StatelessWidget {
  const _HoursRow(this.commitment, {required this.now});

  final Commitment commitment;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final c = commitment;
    final (label, tone) = c.isManual
        ? ('Logged by you', context.colors.onSurfaceVariant)
        : c.isApproved(now)
        ? ('Reviewed', context.colors.primary)
        : ('In review', const Color(0xFFB45309));
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(vertical: 4),
      leading: CircleAvatar(
        backgroundColor: c.cause.color.withValues(alpha: 0.13),
        child: Icon(c.cause.icon, size: 20, color: c.cause.color),
      ),
      title: Text(c.title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text.rich(
        TextSpan(
          children: [
            TextSpan(text: '${Fmt.dayMonth(c.start)} · '),
            TextSpan(
              text: label,
              style: TextStyle(color: tone),
            ),
          ],
        ),
      ),
      trailing: Text(
        '${hoursText(c.hours)} h',
        style: context.text.titleMedium,
      ),
      onTap: () => context.push<void>(
        c.isManual ? LogHoursPage(editing: c) : ShiftPage(commitmentId: c.id),
      ),
    );
  }
}
