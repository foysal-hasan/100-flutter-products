import 'package:medimate/core/core.dart';

import '../../domain/dose.dart';
import '../../domain/dose_book.dart';
import '../../domain/medication.dart';
import '../cubits/dose_actions.dart';
import '../pages/day_page.dart';
import '../pages/refill_sheet.dart';
import 'layout.dart';
import 'med_context.dart';

/// Stock, forecast and refill action.
class SupplyCard extends StatelessWidget {
  const SupplyCard({super.key, required this.medication, required this.book});

  final Medication medication;
  final DoseBook book;

  @override
  Widget build(BuildContext context) {
    final runOut = medication.isPaused ? null : book.runOutDate(medication);
    final left = runOut == null ? null : daysBetween(book.now, runOut);
    final isLow = left != null && left <= context.prefs.refillDays;
    final tone = isLow ? context.colors.error : context.colors.primary;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MetricGrid(
            metrics: [
              Metric(
                label: '${medication.form.unit} in stock',
                value: formatAmount(medication.stock),
              ),
              Metric(label: 'Days left', value: left == null ? '--' : '$left'),
              Metric(
                label: 'Runs out',
                value: runOut == null ? '--' : Fmt.dayMonth(runOut),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (left != null)
            LinearProgressIndicator(
              value: (left / 30).clamp(0.02, 1.0),
              minHeight: 8,
              borderRadius: BorderRadius.circular(8),
              color: tone,
            ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => context.sheet<void>(
                (_) => RefillSheet(medication: medication),
              ),
              icon: const Icon(Icons.add_shopping_cart_rounded),
              label: const Text('Add a refill'),
            ),
          ),
        ],
      ),
    );
  }
}

/// One square per day for the last 30 days.
class AdherenceStrip extends StatelessWidget {
  const AdherenceStrip({super.key, required this.book});

  final DoseBook book;

  @override
  Widget build(BuildContext context) {
    final now = book.now;
    final share = book.adherence(end: now, days: 30);
    final onTime = book.onTimeShare(end: now, days: 30);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MetricGrid(
            columns: 2,
            metrics: [
              Metric(
                label: 'Of planned doses taken',
                value: share == null ? '--' : Fmt.percent(share),
              ),
              Metric(
                label: 'Of those on time',
                value: onTime == null ? '--' : Fmt.percent(onTime),
              ),
            ],
          ),
          const SizedBox(height: 16),
          GridView.count(
            crossAxisCount: 10,
            mainAxisSpacing: 6,
            crossAxisSpacing: 6,
            shrinkWrap: true,
            padding: EdgeInsets.zero,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              for (var i = 29; i >= 0; i--)
                _DaySquare(
                  book: book,
                  day: DateTime(now.year, now.month, now.day - i),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DaySquare extends StatelessWidget {
  const _DaySquare({required this.book, required this.day});

  final DoseBook book;
  final DateTime day;

  @override
  Widget build(BuildContext context) {
    final color = dayColor(context, book, day);
    return Tooltip(
      message: Fmt.weekday(day),
      child: InkWell(
        borderRadius: BorderRadius.circular(7),
        onTap: () => context.push<void>(DayPage(day: day)),
        child: Ink(
          decoration: BoxDecoration(
            color: color ?? context.colors.onSurface.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(7),
          ),
        ),
      ),
    );
  }
}

/// Green when complete, amber when partly taken, red when nothing was. Null
/// without settled doses.
Color? dayColor(BuildContext context, DoseBook book, DateTime day) {
  final doses = book.settledOn(day);
  if (doses.isEmpty) return null;
  final taken = doses.where((d) => d.state == DoseState.taken).length;
  if (taken == doses.length) return const Color(0xFF22A861);
  return taken == 0 ? const Color(0xFFE5605E) : const Color(0xFFF0B040);
}

class RefillHistory extends StatelessWidget {
  const RefillHistory({super.key, required this.medication});

  final Medication medication;

  @override
  Widget build(BuildContext context) {
    final refills =
        context.refills.where((r) => r.medicationId == medication.id).toList()
          ..sort((a, b) => b.at.compareTo(a.at));
    if (refills.isEmpty) return const SizedBox();
    final actions = DoseActions(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader('Refills'),
        Card(
          child: Column(
            children: [
              for (final refill in refills)
                ListTile(
                  title: Text(
                    '+${formatQuantity(refill.quantity, medication.form)}',
                  ),
                  subtitle: Text(
                    [
                      Fmt.date(refill.at),
                      if (refill.cost != null) Fmt.money(refill.cost!),
                    ].join(', '),
                  ),
                  trailing: IconButton(
                    tooltip: 'Remove refill',
                    icon: const Icon(Icons.close_rounded, size: 20),
                    onPressed: () {
                      actions.undoRefill(refill);
                      context.toastWithUndo(
                        'Refill removed',
                        () => actions.refill(refill),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class RecentDoses extends StatelessWidget {
  const RecentDoses({super.key, required this.medication});

  final Medication medication;

  @override
  Widget build(BuildContext context) {
    final logs =
        context.doseLogs.where((l) => l.medicationId == medication.id).toList()
          ..sort((a, b) => b.at.compareTo(a.at));
    if (logs.isEmpty) return const SizedBox();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader('Recent doses'),
        Card(
          child: Column(
            children: [
              for (final DoseLog log in logs.take(8))
                ListTile(
                  dense: true,
                  leading: Icon(
                    log.isTaken
                        ? Icons.check_circle_rounded
                        : Icons.remove_circle_outline_rounded,
                    color: log.isTaken
                        ? const Color(0xFF16A34A)
                        : context.colors.onSurfaceVariant,
                  ),
                  title: Text(
                    '${Fmt.weekday(log.at)}, ${context.prefs.clockOf(log.at)}',
                  ),
                  subtitle: log.note.isEmpty ? null : Text(log.note),
                  onTap: () => context.push<void>(DayPage(day: log.day)),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
