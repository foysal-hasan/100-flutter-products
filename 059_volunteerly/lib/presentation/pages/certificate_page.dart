import 'package:flutter/services.dart';
import 'package:volunteerly/core/core.dart';

import '../../domain/commitment.dart';
import '../../domain/impact.dart';
import '../field_scope.dart';

/// Reviewed hours of a period as a printable record.
class CertificatePage extends StatefulWidget {
  const CertificatePage({super.key});

  @override
  State<CertificatePage> createState() => _CertificatePageState();
}

class _CertificatePageState extends State<CertificatePage> {
  late DateTimeRange _range = _thisYear();

  static DateTimeRange _thisYear() {
    final now = DateTime.now();
    return DateTimeRange(start: DateTime(now.year), end: now.dateOnly);
  }

  Future<void> _pickRange() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      initialDateRange: _range,
      firstDate: DateTime(now.year - 5),
      lastDate: now,
    );
    if (picked != null && mounted) setState(() => _range = picked);
  }

  Future<void> _copy(Certificate record) async {
    await Clipboard.setData(ClipboardData(text: record.asText()));
    if (mounted) context.toast('Record copied');
  }

  @override
  Widget build(BuildContext context) {
    final record = certificate(
      context.watch<CollectionCubit<Commitment>>().items,
      context.myName,
      _range.start,
      _range.end,
      DateTime.now(),
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Certificate')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          OutlinedButton.icon(
            onPressed: _pickRange,
            icon: const Icon(Icons.date_range_rounded),
            label: Text('${Fmt.date(_range.start)} to ${Fmt.date(_range.end)}'),
          ),
          const SizedBox(height: Gap.lg),
          _Paper(record: record),
          const SizedBox(height: Gap.lg),
          FilledButton.icon(
            onPressed: record.lines.isEmpty ? null : () => _copy(record),
            icon: const Icon(Icons.copy_rounded),
            label: const Text('Copy as text'),
          ),
          const SizedBox(height: Gap.md),
          Text(
            'Only hours the groups had 48 hours to review are listed. Hours you logged yourself are left out.',
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _Paper extends StatelessWidget {
  const _Paper({required this.record});

  final Certificate record;

  static const _ink = Color(0xFF14532D);

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(8),
    decoration: BoxDecoration(
      color: const Color(0xFFFFFDF5),
      borderRadius: BorderRadius.circular(12),
      boxShadow: const [
        BoxShadow(
          color: Color(0x22000000),
          blurRadius: 18,
          offset: Offset(0, 6),
        ),
      ],
    ),
    child: Container(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
      decoration: BoxDecoration(
        border: Border.all(color: _ink.withValues(alpha: 0.5), width: 1.5),
        borderRadius: BorderRadius.circular(6),
      ),
      child: DefaultTextStyle.merge(
        style: const TextStyle(color: Color(0xFF1F2937)),
        child: Column(
          children: [
            const Icon(Icons.eco_rounded, size: 38, color: _ink),
            const SizedBox(height: Gap.sm),
            const Text('Volunteer record of'),
            const SizedBox(height: Gap.xs),
            Text(
              record.name,
              textAlign: TextAlign.center,
              style: context.text.headlineMedium?.copyWith(color: _ink),
            ),
            const SizedBox(height: Gap.xl),
            if (record.lines.isEmpty)
              const Padding(
                padding: EdgeInsets.all(Gap.xl),
                child: Text(
                  'No reviewed hours in this period.',
                  textAlign: TextAlign.center,
                ),
              ),
            for (final line in record.lines)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 7),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        line.group,
                        style: context.text.titleSmall?.copyWith(
                          color: const Color(0xFF1F2937),
                        ),
                      ),
                    ),
                    Text(
                      '${line.shifts} ${line.shifts == 1 ? 'shift' : 'shifts'}',
                    ),
                    SizedBox(
                      width: 64,
                      child: Text(
                        '${hoursText(line.hours)} h',
                        textAlign: TextAlign.end,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
            Divider(height: 32, color: _ink.withValues(alpha: 0.4)),
            Text(
              '${hoursText(record.total)} hours',
              style: context.text.headlineLarge?.copyWith(color: _ink),
            ),
          ],
        ),
      ),
    ),
  );
}
