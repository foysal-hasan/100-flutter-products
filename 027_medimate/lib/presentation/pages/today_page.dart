import 'package:medimate/core/core.dart';

import '../../domain/dose_book.dart';
import '../../domain/medication.dart';
import '../widgets/dose_list.dart';
import '../widgets/layout.dart';
import '../widgets/med_context.dart';
import '../widgets/person_switcher.dart';
import '../widgets/pill_art.dart';
import 'alerts_page.dart';
import 'as_needed_sheet.dart';
import 'medication_form_page.dart';
import 'med_settings_page.dart';

class TodayPage extends StatefulWidget {
  const TodayPage({super.key});

  @override
  State<TodayPage> createState() => _TodayPageState();
}

class _TodayPageState extends State<TodayPage> {
  /// Days from today.
  int _offset = 0;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final day = DateTime(now.year, now.month, now.day + _offset);
    final unread = unreadAlerts(context);
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: const PersonSwitcher(),
        actions: [
          IconButton(
            tooltip: 'Alerts',
            onPressed: () => context.push<void>(const AlertsPage()),
            icon: Badge.count(
              count: unread,
              isLabelVisible: unread > 0,
              child: const Icon(Icons.notifications_none_rounded),
            ),
          ),
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push<void>(const MedSettingsPage()),
            icon: const Icon(Icons.settings_outlined),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: CollectionView<Medication>(
        builder: (context, _) {
          final book = context.book;
          final doses = book.forDay(day);
          final extras = book.medications
              .where((m) => m.isAsNeeded && !m.hasEnded(now))
              .toList();
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
            children: [
              _DayStrip(
                book: book,
                offset: _offset,
                onSelected: (offset) => setState(() => _offset = offset),
              ),
              const SizedBox(height: 14),
              if (book.medications.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 40),
                  child: EmptyState(
                    icon: Icons.medication_outlined,
                    title: 'Nothing scheduled',
                    message: 'Add a medication to build the daily list.',
                    actionLabel: 'Add medication',
                    onAction: () =>
                        context.push<void>(const MedicationFormPage()),
                  ),
                )
              else ...[
                _DaySummary(day: day, doses: doses, streak: book.streak),
                const SizedBox(height: 16),
                DoseList(doses: doses),
              ],
              if (extras.isNotEmpty) ...[
                const SectionHeader(
                  'When needed',
                  padding: EdgeInsets.only(top: 8, bottom: 12),
                ),
                for (final med in extras)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _AsNeededRow(medication: med),
                  ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _DayStrip extends StatelessWidget {
  const _DayStrip({
    required this.book,
    required this.offset,
    required this.onSelected,
  });

  final DoseBook book;
  final int offset;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 6,
    children: [
      for (var i = -4; i <= 2; i++)
        Expanded(
          child: _DayCell(
            day: DateTime(book.now.year, book.now.month, book.now.day + i),
            book: book,
            isSelected: i == offset,
            onTap: () => onSelected(i),
          ),
        ),
    ],
  );
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.book,
    required this.isSelected,
    required this.onTap,
  });

  final DateTime day;
  final DoseBook book;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final doses = book.forDay(day);
    final taken = doses.where((d) => d.state == DoseState.taken).length;
    final color = isSelected
        ? context.colors.onPrimary
        : context.colors.onSurface;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(
          color: isSelected
              ? context.colors.primary
              : context.colors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected
                ? context.colors.primary
                : context.colors.outlineVariant,
          ),
        ),
        child: Column(
          children: [
            Text(
              day.isSameDay(book.now) ? 'Today' : Fmt.pattern('EEE', day),
              maxLines: 1,
              overflow: TextOverflow.clip,
              softWrap: false,
              style: context.text.labelSmall?.copyWith(color: color),
            ),
            const SizedBox(height: 4),
            Text(
              '${day.day}',
              style: context.text.titleMedium?.copyWith(color: color),
            ),
            const SizedBox(height: 6),
            SizedBox(
              width: 26,
              child: LinearProgressIndicator(
                value: doses.isEmpty ? 0 : taken / doses.length,
                minHeight: 4,
                borderRadius: BorderRadius.circular(4),
                color: isSelected ? Colors.white : const Color(0xFF16A34A),
                backgroundColor: color.withValues(alpha: 0.2),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DaySummary extends StatelessWidget {
  const _DaySummary({
    required this.day,
    required this.doses,
    required this.streak,
  });

  final DateTime day;
  final List<PlannedDose> doses;
  final int streak;

  @override
  Widget build(BuildContext context) {
    final prefs = context.prefs;
    final taken = doses.where((d) => d.state == DoseState.taken).length;
    final open = doses.where((d) => d.isOpen).toList();
    final late = open.where((d) => d.state == DoseState.late).length;
    final isToday = day.isSameDay(DateTime.now());
    final title = doses.isEmpty
        ? 'No doses planned'
        : open.isEmpty
        ? 'All recorded'
        : !isToday
        ? '${open.length} not recorded'
        : 'Next at ${prefs.clock(open.firstWhere((d) => d.state != DoseState.late, orElse: () => open.first).minutes)}';
    final detail = [
      if (isToday && late > 0) '$late late',
      if (isToday && streak > 1) '$streak days without a miss',
      if (!isToday) Fmt.weekday(day),
    ].join('  ·  ');
    return Row(
      children: [
        ProgressRing(
          value: doses.isEmpty ? 0 : taken / doses.length,
          size: 72,
          thickness: 8,
          color: const Color(0xFF16A34A),
          child: Text(
            '$taken/${doses.length}',
            style: context.text.titleMedium,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: context.text.headlineSmall),
              if (detail.isNotEmpty)
                Text(
                  detail,
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AsNeededRow extends StatelessWidget {
  const _AsNeededRow({required this.medication});

  final Medication medication;

  @override
  Widget build(BuildContext context) {
    final status = asNeededStatus(medication, context.doseLogs, DateTime.now());
    final last = status.lastTakenAt;
    void open() =>
        context.sheet<void>((_) => AsNeededSheet(medication: medication));
    return InfoRow(
      leading: PillArt.of(medication),
      title: '${medication.name} ${medication.strength}',
      subtitle: status.nextAt != null
          ? 'Your limit: not before ${context.prefs.clockOf(status.nextAt!)}'
          : last == null
          ? 'Not recorded yet'
          : 'Last taken ${Fmt.ago(last)}',
      trailing: FilledButton.tonal(
        style: FilledButton.styleFrom(minimumSize: const Size(64, 42)),
        onPressed: open,
        child: const Text('Log'),
      ),
      onTap: open,
    );
  }
}
