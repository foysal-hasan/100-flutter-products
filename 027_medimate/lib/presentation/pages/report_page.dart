import 'package:flutter/services.dart';
import 'package:medimate/core/core.dart';

import '../../domain/report.dart';
import '../widgets/fields.dart';
import '../widgets/med_context.dart';

/// Text summary to bring to an appointment.
class ReportPage extends StatefulWidget {
  const ReportPage({super.key});

  @override
  State<ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends State<ReportPage> {
  int _days = 30;

  @override
  Widget build(BuildContext context) {
    final personId = context.prefs.personId;
    final text = buildReport(
      personName: context.personName(personId),
      book: context.book,
      measurements: context.measurements,
      personId: personId,
      days: _days,
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Summary for a visit')),
      bottomNavigationBar: BottomAction(
        label: 'Copy text',
        icon: Icons.copy_rounded,
        onPressed: () async {
          await Clipboard.setData(ClipboardData(text: text));
          if (context.mounted) context.toast('Summary copied');
        },
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
        children: [
          ChoiceChips<int>(
            values: const [7, 30, 45],
            selected: _days,
            labelOf: (d) => '$d days',
            onSelected: (d) => setState(() => _days = d),
          ),
          const SizedBox(height: 14),
          AppCard(
            child: SizedBox(
              width: double.infinity,
              child: SelectableText(
                text,
                style: context.text.bodyMedium?.copyWith(height: 1.55),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
