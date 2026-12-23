import 'package:medimate/core/core.dart';

import '../../domain/dose_book.dart';
import '../../domain/medication.dart';
import '../widgets/layout.dart';
import '../widgets/med_context.dart';
import '../widgets/medication_sections.dart';
import 'day_page.dart';
import 'medication_page.dart';
import 'report_page.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  int _monthOffset = 0;

  @override
  Widget build(BuildContext context) {
    final book = context.book;
    final now = book.now;
    final month = DateTime(now.year, now.month + _monthOffset);
    final last = _monthOffset == 0
        ? now
        : DateTime(month.year, month.month + 1, 0);
    final share = book.adherence(end: last, days: last.day);
    final onTime = book.onTimeShare(end: last, days: last.day);
    final planned = book.medications.where((m) => !m.isAsNeeded).toList();
    return Scaffold(
      appBar: AppBar(
        title: const Text('History'),
        actions: [
          IconButton(
            tooltip: 'Summary for a visit',
            onPressed: () => context.push<void>(const ReportPage()),
            icon: const Icon(Icons.summarize_outlined),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: CollectionView<Medication>(
        builder: (context, _) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
          children: [
            AppCard(
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          Fmt.pattern('MMMM y', month),
                          style: context.text.titleLarge,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Previous month',
                        onPressed: () => setState(() => _monthOffset--),
                        icon: const Icon(Icons.chevron_left_rounded),
                      ),
                      IconButton(
                        tooltip: 'Next month',
                        onPressed: _monthOffset < 0
                            ? () => setState(() => _monthOffset++)
                            : null,
                        icon: const Icon(Icons.chevron_right_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _MonthGrid(book: book, month: month),
                  const SizedBox(height: 14),
                  const _Legend(),
                ],
              ),
            ),
            const SizedBox(height: 12),
            AppCard(
              child: MetricGrid(
                metrics: [
                  Metric(
                    label: 'Doses taken',
                    value: share == null ? '--' : Fmt.percent(share),
                  ),
                  Metric(
                    label: 'On time',
                    value: onTime == null ? '--' : Fmt.percent(onTime),
                  ),
                  Metric(label: 'Day streak', value: '${book.streak}'),
                ],
              ),
            ),
            if (planned.isNotEmpty) const SectionHeader('By medication'),
            for (final med in planned)
              _MedicationBar(
                medication: med,
                value: context.bookOf(med).adherence(end: last, days: last.day),
              ),
          ],
        ),
      ),
    );
  }
}

class _MonthGrid extends StatelessWidget {
  const _MonthGrid({required this.book, required this.month});

  final DoseBook book;
  final DateTime month;

  @override
  Widget build(BuildContext context) {
    final lead = month.weekday - 1;
    final count = DateTime(month.year, month.month + 1, 0).day;
    return Column(
      children: [
        Row(
          children: [
            for (final name in const ['M', 'T', 'W', 'T', 'F', 'S', 'S'])
              Expanded(
                child: Text(
                  name,
                  textAlign: TextAlign.center,
                  style: context.text.labelSmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        for (var row = 0; row * 7 < lead + count; row++)
          Row(
            children: [
              for (var col = 0; col < 7; col++)
                Expanded(
                  child: switch (row * 7 + col - lead + 1) {
                    final day when day >= 1 && day <= count => _MonthDay(
                      book: book,
                      day: DateTime(month.year, month.month, day),
                    ),
                    _ => const SizedBox(),
                  },
                ),
            ],
          ),
      ],
    );
  }
}

class _MonthDay extends StatelessWidget {
  const _MonthDay({required this.book, required this.day});

  final DoseBook book;
  final DateTime day;

  @override
  Widget build(BuildContext context) {
    final isFuture = day.isAfter(book.now);
    final color = dayColor(context, book, day);
    final isToday = day.isSameDay(book.now);
    return Padding(
      padding: const EdgeInsets.all(2),
      child: AspectRatio(
        aspectRatio: 1.08,
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: isFuture ? null : () => context.push<void>(DayPage(day: day)),
          child: Ink(
            decoration: BoxDecoration(
              color: color?.withValues(alpha: 0.24),
              borderRadius: BorderRadius.circular(10),
              border: isToday
                  ? Border.all(color: context.colors.primary, width: 2)
                  : null,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '${day.day}',
                  style: context.text.labelLarge?.copyWith(
                    color: isFuture ? context.colors.outline : null,
                    height: 1.2,
                  ),
                ),
                CircleAvatar(
                  radius: 2.5,
                  backgroundColor: color ?? Colors.transparent,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 16,
    runSpacing: 6,
    children: [
      for (final (label, color) in const [
        ('All taken', Color(0xFF22A861)),
        ('Some', Color(0xFFF0B040)),
        ('None', Color(0xFFE5605E)),
      ])
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 6,
          children: [
            CircleAvatar(radius: 4, backgroundColor: color),
            Text(label, style: context.text.bodySmall),
          ],
        ),
    ],
  );
}

class _MedicationBar extends StatelessWidget {
  const _MedicationBar({required this.medication, required this.value});

  final Medication medication;
  final double? value;

  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(8),
    onTap: () =>
        context.push<void>(MedicationPage(medicationId: medication.id)),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  medication.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                value == null ? 'Not planned' : Fmt.percent(value!),
                style: context.text.titleSmall,
              ),
            ],
          ),
          const SizedBox(height: 6),
          LinearProgressIndicator(
            value: value ?? 0,
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
          ),
        ],
      ),
    ),
  );
}
