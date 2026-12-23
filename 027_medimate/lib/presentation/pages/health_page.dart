import 'package:medimate/core/core.dart';

import '../../domain/care.dart';
import '../widgets/care_style.dart';
import '../widgets/layout.dart';
import '../widgets/med_context.dart';
import 'contact_form_page.dart';
import 'contact_page.dart';
import 'measure_form_sheet.dart';
import 'measure_page.dart';
import 'visit_form_page.dart';

class HealthPage extends StatelessWidget {
  const HealthPage({super.key});

  @override
  Widget build(BuildContext context) {
    final personId = context.prefs.personId;
    final now = DateTime.now();
    final visits =
        context.visits
            .where((v) => v.personId == personId && v.at.isAfter(now))
            .toList()
          ..sort((a, b) => a.at.compareTo(b.at));
    return Scaffold(
      appBar: AppBar(title: Text("${context.personName(personId)}'s health")),
      body: CollectionView<Measurement>(
        builder: (context, all) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
          children: [
            const SectionHeader(
              'Measurements',
              padding: EdgeInsets.only(top: 4, bottom: 12),
            ),
            for (final kind in MeasureKind.values)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _MeasureCard(
                  kind: kind,
                  readings: readingsOf(all, kind, personId),
                ),
              ),
            SectionHeader(
              'Upcoming visits',
              actionLabel: 'Add visit',
              onAction: () => context.push<void>(const VisitFormPage()),
            ),
            if (visits.isEmpty)
              const AppCard(child: Text('No visits planned.')),
            for (final visit in visits)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: VisitCard(visit: visit),
              ),
            SectionHeader(
              'Doctors and pharmacy',
              actionLabel: 'Add',
              onAction: () => context.push<void>(const ContactFormPage()),
            ),
            for (final contact in context.contacts)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: InfoRow(
                  leading: TintedIcon(contactIcon(contact.kind)),
                  title: contact.name,
                  subtitle: contact.specialty.isEmpty
                      ? contact.kind.label
                      : contact.specialty,
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () =>
                      context.push<void>(ContactPage(contactId: contact.id)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _MeasureCard extends StatelessWidget {
  const _MeasureCard({required this.kind, required this.readings});

  final MeasureKind kind;
  final List<Measurement> readings;

  @override
  Widget build(BuildContext context) {
    final latest = readings.firstOrNull;
    final color = measureColor(kind);
    return AppCard(
      padding: const EdgeInsets.all(14),
      onTap: () => latest == null
          ? context.sheet<void>((_) => MeasureFormSheet(kind: kind))
          : context.push<void>(MeasurePage(kind: kind)),
      child: Row(
        children: [
          TintedIcon(measureIcon(kind), color: color),
          const SizedBox(width: 14),
          Expanded(
            flex: 5,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  kind.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    latest == null
                        ? 'Add a reading'
                        : '${latest.display} ${kind.unit}',
                    style: context.text.titleMedium,
                  ),
                ),
                if (latest != null)
                  Text(Fmt.ago(latest.at), style: context.text.labelSmall),
              ],
            ),
          ),
          const SizedBox(width: 10),
          if (readings.length > 1)
            Expanded(
              flex: 4,
              child: LineChart(
                height: 42,
                strokeWidth: 2,
                color: color,
                values: [
                  for (final m in readings.take(10).toList().reversed) m.value,
                ],
              ),
            )
          else
            Icon(
              latest == null ? Icons.add_rounded : Icons.chevron_right_rounded,
            ),
        ],
      ),
    );
  }
}

class VisitCard extends StatelessWidget {
  const VisitCard({super.key, required this.visit});

  final Visit visit;

  @override
  Widget build(BuildContext context) {
    final contact = context.contacts
        .where((c) => c.id == visit.contactId)
        .firstOrNull;
    return InfoRow(
      onTap: () => context.push<void>(VisitFormPage(visit: visit)),
      leading: Container(
        width: 52,
        padding: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(
          color: context.colors.primary.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(
              '${visit.at.day}',
              style: context.text.titleLarge?.copyWith(
                color: context.colors.primary,
                height: 1.15,
              ),
            ),
            Text(
              Fmt.pattern('MMM', visit.at),
              style: context.text.labelSmall?.copyWith(
                color: context.colors.primary,
              ),
            ),
          ],
        ),
      ),
      title: visit.purpose,
      subtitle:
          '${contact?.name ?? 'Removed contact'}\n${Fmt.pattern('EEEE', visit.at)} at ${context.prefs.clockOf(visit.at)}',
      trailing: const Icon(Icons.chevron_right_rounded),
    );
  }
}
