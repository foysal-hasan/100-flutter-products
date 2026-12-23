import 'package:calcify/core/core.dart';

import '../../domain/calculation.dart';
import '../../domain/sheet.dart';
import '../cubits/settings_cubit.dart';
import '../widgets/shared.dart';
import 'sheet_page.dart';

class SheetsPage extends StatefulWidget {
  const SheetsPage({super.key});

  @override
  State<SheetsPage> createState() => _SheetsPageState();
}

class _SheetsPageState extends State<SheetsPage> {
  final _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  void _create() {
    final sheet = Sheet(
      id: newId(),
      title: 'Untitled',
      text: '',
      updatedAt: DateTime.now(),
    );
    context.read<CollectionCubit<Sheet>>().add(sheet);
    context.push<void>(SheetPage(id: sheet.id));
  }

  void _remove(Sheet sheet) {
    final cubit = context.read<CollectionCubit<Sheet>>()..remove(sheet.id);
    context.showUndo('${sheet.title} deleted', () => cubit.add(sheet));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Sheets')),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: _create,
      icon: const Icon(Icons.add_rounded),
      label: const Text('New sheet'),
    ),
    body: CollectionView<Sheet>(
      empty: EmptyState(
        icon: Icons.notes_rounded,
        title: 'Think in numbers and words',
        message:
            'A sheet adds up while you write. Good for budgets and quotes.',
        actionLabel: 'New sheet',
        onAction: _create,
      ),
      builder: (context, all) {
        final q = _query.text.trim().toLowerCase();
        final sheets =
            all
                .where((s) => '${s.title} ${s.text}'.toLowerCase().contains(q))
                .toList()
              ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 100),
          children: [
            SearchField(
              controller: _query,
              hint: 'Search sheets',
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 14),
            if (sheets.isEmpty)
              EmptyState(
                icon: Icons.search_off_rounded,
                title: 'No matching sheet',
                actionLabel: 'Clear search',
                onAction: () => setState(_query.clear),
              ),
            for (final sheet in sheets)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _SheetCard(sheet, onRemove: () => _remove(sheet)),
              ),
          ],
        );
      },
    ),
  );
}

class _SheetCard extends StatelessWidget {
  const _SheetCard(this.sheet, {required this.onRemove});

  final Sheet sheet;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final degrees = context.select((SettingsCubit c) => c.state.degrees);
    final variables = context.watch<CollectionCubit<Variable>>().items;
    final result = sheetResult(
      evaluateSheet(
        sheet.text,
        degrees: degrees,
        variables: variableMap(variables),
      ),
    );
    final lines = sheet.text.split('\n').where((l) => l.trim().isNotEmpty);
    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 4, 14),
      onTap: () => context.push<void>(SheetPage(id: sheet.id)),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(sheet.title, style: context.text.titleMedium),
                const SizedBox(height: 2),
                Text(
                  lines.isEmpty
                      ? 'Empty'
                      : lines.take(3).join('\n').replaceAll('# ', ''),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (result != null)
                Text(
                  context.shown(result, decimals: 2),
                  style: context.text.titleLarge?.copyWith(
                    color: context.colors.primary,
                  ),
                ),
              Text(
                Fmt.ago(sheet.updatedAt),
                style: context.text.labelSmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
          IconButton(
            tooltip: 'Delete ${sheet.title}',
            onPressed: onRemove,
            icon: const Icon(Icons.close_rounded, size: 20),
          ),
        ],
      ),
    );
  }
}
