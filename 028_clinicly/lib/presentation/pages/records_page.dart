import 'package:clinicly/core/core.dart';

import '../../domain/patient.dart';
import '../../domain/record.dart';
import '../widgets/care_context.dart';
import 'record_page.dart';

class RecordsPage extends StatefulWidget {
  const RecordsPage({super.key});

  @override
  State<RecordsPage> createState() => _RecordsPageState();
}

class _RecordsPageState extends State<RecordsPage> {
  final _search = TextEditingController();
  RecordKind? _kind;
  String? _patientId;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Records'),
      actions: [
        PopupMenuButton<String>(
          tooltip: 'Choose patient',
          icon: const Icon(Icons.group_outlined),
          onSelected: (id) =>
              setState(() => _patientId = id.isEmpty ? null : id),
          itemBuilder: (_) => [
            const PopupMenuItem(value: '', child: Text('Everyone')),
            for (final patient
                in context.read<CollectionCubit<Patient>>().items)
              PopupMenuItem(value: patient.id, child: Text(patient.name)),
          ],
        ),
        const SizedBox(width: 6),
      ],
    ),
    body: CollectionView<MedicalRecord>(
      empty: const EmptyState(
        icon: Icons.folder_open_rounded,
        title: 'No records yet',
        message: 'Summaries, prescriptions and results appear after a visit.',
      ),
      builder: (context, all) {
        final needle = _search.text.trim().toLowerCase();
        final shown =
            all
                .where(
                  (r) =>
                      (_kind == null || r.kind == _kind) &&
                      (_patientId == null || r.patientId == _patientId) &&
                      '${r.title} ${r.body}'.toLowerCase().contains(needle),
                )
                .toList()
              ..sort((a, b) => b.at.compareTo(a.at));
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
              child: SearchField(
                controller: _search,
                hint: 'Search records',
                onChanged: (_) => setState(() {}),
              ),
            ),
            ChoiceChips<RecordKind?>(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              values: const [null, ...RecordKind.values],
              selected: _kind,
              labelOf: (k) => k?.label ?? 'All',
              onSelected: (k) => setState(() => _kind = k),
            ),
            if (_patientId != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: InputChip(
                    label: Text('Only ${context.patientName(_patientId!)}'),
                    onDeleted: () => setState(() => _patientId = null),
                  ),
                ),
              ),
            const SizedBox(height: 8),
            Expanded(
              child: shown.isEmpty
                  ? EmptyState(
                      icon: Icons.search_off_rounded,
                      title: 'Nothing found',
                      message: 'No record matches this search.',
                      actionLabel: 'Clear filters',
                      onAction: () => setState(() {
                        _search.clear();
                        _kind = null;
                        _patientId = null;
                      }),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                      itemCount: shown.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (_, i) => RecordRow(record: shown[i]),
                    ),
            ),
          ],
        );
      },
    ),
  );
}
