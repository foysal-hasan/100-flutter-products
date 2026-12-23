import 'package:flutter/services.dart';
import 'package:clinicly/core/core.dart';

import '../../domain/doctor.dart';
import '../../domain/record.dart';
import '../widgets/care_context.dart';
import '../widgets/layout.dart';
import '../widgets/portrait.dart';
import 'chat_page.dart';
import 'doctor_page.dart';
import 'find_page.dart';
import 'visit_page.dart';

class RecordPage extends StatelessWidget {
  const RecordPage({super.key, required this.recordId});

  final String recordId;

  Future<void> _copy(BuildContext context, MedicalRecord record) async {
    final text = [
      record.title,
      Fmt.date(record.at),
      '',
      record.body,
      for (final l in record.lines) '${l.label}: ${l.value} (${l.note})',
    ].join('\n');
    await Clipboard.setData(ClipboardData(text: text));
    if (context.mounted) context.toast('Record copied');
  }

  @override
  Widget build(BuildContext context) {
    final record = context.records.where((r) => r.id == recordId).firstOrNull;
    if (record == null) return const Scaffold();
    final doctor = context.doctor(record.doctorId);
    final (icon, color) = recordStyle(record.kind);
    final referTo = Specialty.values.asNameMap()[record.referTo];
    return Scaffold(
      appBar: AppBar(
        title: Text(record.kind.label),
        actions: [
          IconButton(
            tooltip: 'Copy record',
            onPressed: () => _copy(context, record),
            icon: const Icon(Icons.copy_rounded),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          Row(
            children: [
              TintedIcon(icon, color: color, size: 58),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(record.title, style: context.text.headlineSmall),
                    Text(
                      '${context.patientName(record.patientId)}, ${Fmt.date(record.at)}',
                      style: context.text.bodyMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            record.body,
            style: context.text.bodyLarge?.copyWith(height: 1.5),
          ),
          if (record.lines.isNotEmpty) ...[
            const SizedBox(height: 18),
            Card(
              child: Column(
                children: [
                  for (final (i, line) in record.lines.indexed) ...[
                    if (i > 0) const Divider(indent: 16),
                    ListTile(
                      title: Text(line.label, style: context.text.titleSmall),
                      subtitle: Text(line.note),
                      trailing: Text(
                        line.value,
                        style: context.text.titleMedium,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
          if (referTo != null) ...[
            const SizedBox(height: 18),
            FilledButton(
              onPressed: () => context.push<void>(FindPage(specialty: referTo)),
              child: const Text('Find a specialist'),
            ),
          ],
          const SectionHeader('From'),
          if (doctor != null)
            InfoRow(
              leading: Portrait(doctor: doctor, size: 52),
              title: doctor.name,
              subtitle: doctor.specialty.label,
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push<void>(DoctorPage(doctorId: doctor.id)),
            ),
          const SizedBox(height: 14),
          Row(
            spacing: 12,
            children: [
              if (record.appointmentId != null)
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => context.push<void>(
                      VisitPage(visitId: record.appointmentId!),
                    ),
                    child: const Text('Open visit'),
                  ),
                ),
              Expanded(
                child: OutlinedButton(
                  onPressed: () =>
                      context.push<void>(ChatPage(doctorId: record.doctorId)),
                  child: const Text('Ask a question'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class RecordRow extends StatelessWidget {
  const RecordRow({super.key, required this.record});

  final MedicalRecord record;

  @override
  Widget build(BuildContext context) {
    final (icon, color) = recordStyle(record.kind);
    return InfoRow(
      leading: TintedIcon(icon, color: color),
      title: record.title,
      subtitle:
          '${record.kind.label}, ${context.patientName(record.patientId)}, ${Fmt.dayMonth(record.at)}',
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: () => context.push<void>(RecordPage(recordId: record.id)),
    );
  }
}
