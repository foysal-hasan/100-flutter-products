import 'package:medimate/core/core.dart';

import '../../domain/dose_book.dart';
import '../../domain/medication.dart';
import '../widgets/layout.dart';
import '../widgets/med_context.dart';
import '../widgets/medication_sections.dart';
import '../widgets/pill_art.dart';
import 'as_needed_sheet.dart';
import 'contact_page.dart';
import 'medication_form_page.dart';

class MedicationPage extends StatelessWidget {
  const MedicationPage({super.key, required this.medicationId});

  final String medicationId;

  Future<void> _delete(BuildContext context, Medication med) async {
    final confirmed = await context.confirm(
      title: 'Delete ${med.name}?',
      message:
          'Its doses leave your history. Pause it instead to keep the record.',
      action: 'Delete',
    );
    if (!confirmed || !context.mounted) return;
    context
      ..removeWithUndo<Medication>(med, '${med.name} deleted')
      ..pop<void>();
  }

  void _togglePause(BuildContext context, Medication med) => context
      .read<CollectionCubit<Medication>>()
      .update(med.paused(med.isPaused ? null : DateTime.now().dateOnly));

  @override
  Widget build(BuildContext context) {
    final med = context.medications
        .where((m) => m.id == medicationId)
        .firstOrNull;
    if (med == null) return const Scaffold();
    final book = context.bookOf(med);
    final contact = context.contacts
        .where((c) => c.id == med.contactId)
        .firstOrNull;
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: med.isPaused ? 'Resume' : 'Pause',
            icon: Icon(
              med.isPaused
                  ? Icons.play_circle_outline_rounded
                  : Icons.pause_circle_outline_rounded,
            ),
            onPressed: () => _togglePause(context, med),
          ),
          IconButton(
            tooltip: 'Edit medication',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () =>
                context.push<void>(MedicationFormPage(medication: med)),
          ),
          IconButton(
            tooltip: 'Delete medication',
            icon: const Icon(Icons.delete_outline_rounded),
            onPressed: () => _delete(context, med),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
        children: [
          Row(
            children: [
              PillArt.of(med, size: 92),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(med.name, style: context.text.headlineMedium),
                    Text(
                      '${med.strength} ${med.form.label.toLowerCase()}',
                      style: context.text.bodyLarge?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                    if (med.isPaused) ...[
                      const SizedBox(height: 6),
                      Pill(
                        'Paused since ${Fmt.dayMonth(med.pausedFrom!)}',
                        color: context.colors.tertiary,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SupplyCard(medication: med, book: book),
          if (med.isAsNeeded) ...[
            const SectionHeader('Your limits'),
            AsNeededSummary(
              medication: med,
              status: asNeededStatus(med, context.doseLogs, DateTime.now()),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () =>
                  context.sheet<void>((_) => AsNeededSheet(medication: med)),
              child: const Text('Record a dose'),
            ),
          ] else ...[
            const SectionHeader('Last 30 days'),
            AdherenceStrip(book: book),
          ],
          const SectionHeader('Plan'),
          _PlanCard(medication: med),
          if (contact != null) ...[
            const SizedBox(height: 10),
            InfoRow(
              leading: const TintedIcon(Icons.medical_services_outlined),
              title: contact.name,
              subtitle: 'Prescriber, ${contact.specialty}',
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () =>
                  context.push<void>(ContactPage(contactId: contact.id)),
            ),
          ],
          RefillHistory(medication: med),
          RecentDoses(medication: med),
        ],
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({required this.medication});

  final Medication medication;

  @override
  Widget build(BuildContext context) {
    final med = medication;
    final prefs = context.prefs;
    final rows = [
      ('Repeats', describeRepeat(med)),
      if (med.times.isNotEmpty)
        ('Times', med.times.map(prefs.clock).join(', ')),
      ('Amount', formatQuantity(med.quantity, med.form)),
      if (med.meal != MealTiming.any) ('Food', med.meal.label),
      ('Started', Fmt.date(med.startDate)),
      if (med.endDate != null) ('Last day', Fmt.date(med.endDate!)),
    ];
    return AppCard(
      child: Column(
        spacing: 12,
        children: [
          for (final (label, value) in rows)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 92,
                  child: Text(
                    label,
                    style: context.text.bodyMedium?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ),
                Expanded(child: Text(value, style: context.text.titleSmall)),
              ],
            ),
          if (med.notes.isNotEmpty) ...[
            const Divider(),
            SizedBox(width: double.infinity, child: Text(med.notes)),
          ],
        ],
      ),
    );
  }
}
