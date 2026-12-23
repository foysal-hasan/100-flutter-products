import 'package:daybook/core/core.dart';
import 'package:flutter/services.dart';

import '../../domain/diary_search.dart';
import '../diary_context.dart';
import '../widgets/journal_picker.dart';

/// Copies a journal and period as Markdown.
class ExportPage extends StatefulWidget {
  const ExportPage({super.key});

  @override
  State<ExportPage> createState() => _ExportPageState();
}

class _ExportPageState extends State<ExportPage> {
  String? _journalId;
  int? _year;

  Future<void> _copy(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (mounted) context.toast('Copied, ready to paste');
  }

  @override
  Widget build(BuildContext context) {
    final all = context.watchEntries();
    final years = {for (final e in all) e.date.year}.toList()
      ..sort((a, b) => b.compareTo(a));
    final entries = all
        .where(
          (e) =>
              (_journalId == null || e.journalId == _journalId) &&
              (_year == null || e.date.year == _year),
        )
        .toList();
    final text = toMarkdown(entries, longDate);
    return Scaffold(
      appBar: AppBar(title: const Text('Export')),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(16),
        child: FilledButton.icon(
          onPressed: entries.isEmpty ? null : () => _copy(text),
          icon: const Icon(Icons.copy_rounded),
          label: Text('Copy ${countLabel(entries.length, 'entry', 'entries')}'),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          JournalPicker(
            includeAll: true,
            selected: _journalId,
            onSelected: (id) => setState(() => _journalId = id),
          ),
          const SizedBox(height: 8),
          ChoiceChips<int?>(
            values: [null, ...years],
            selected: _year,
            labelOf: (y) => y == null ? 'All years' : '$y',
            onSelected: (y) => setState(() => _year = y),
          ),
          const SectionHeader('Preview'),
          AppCard(
            child: Text(
              entries.isEmpty
                  ? 'No entries match.'
                  : text.length > 900
                  ? '${text.substring(0, 900)}…'
                  : text,
              style: context.text.bodyMedium?.copyWith(height: 1.5),
            ),
          ),
        ],
      ),
    );
  }
}
