import 'package:medimate/core/core.dart';

import '../../domain/dose_book.dart';
import '../../domain/medication.dart';
import '../widgets/med_context.dart';
import '../widgets/pill_art.dart';
import 'medication_form_page.dart';
import 'medication_page.dart';
import 'refill_sheet.dart';

enum _Filter {
  all('All'),
  low('Running low'),
  planned('Planned'),
  asNeeded('As needed'),
  inactive('Paused or ended');

  const _Filter(this.label);

  final String label;
}

class CabinetPage extends StatefulWidget {
  const CabinetPage({super.key});

  @override
  State<CabinetPage> createState() => _CabinetPageState();
}

class _CabinetPageState extends State<CabinetPage> {
  final _search = TextEditingController();
  _Filter _filter = _Filter.all;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  bool _matches(Medication med, DoseBook book, int refillDays) {
    final needle = _search.text.trim().toLowerCase();
    if (!med.name.toLowerCase().contains(needle)) return false;
    final inactive = med.isPaused || med.hasEnded(book.now);
    final left = book.daysLeft(med);
    return switch (_filter) {
      _Filter.all => true,
      _Filter.low => !inactive && left != null && left <= refillDays,
      _Filter.planned => !med.isAsNeeded && !inactive,
      _Filter.asNeeded => med.isAsNeeded,
      _Filter.inactive => inactive,
    };
  }

  @override
  Widget build(BuildContext context) {
    final book = context.book;
    final prefs = context.prefs;
    final shown =
        book.medications
            .where((m) => _matches(m, book, prefs.refillDays))
            .toList()
          ..sort((a, b) {
            final byStock = (book.daysLeft(a) ?? 999).compareTo(
              book.daysLeft(b) ?? 999,
            );
            return byStock != 0 ? byStock : a.name.compareTo(b.name);
          });
    return Scaffold(
      appBar: AppBar(
        title: Text("${context.personName(prefs.personId)}'s cabinet"),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add_medication',
        onPressed: () => context.push<void>(const MedicationFormPage()),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add'),
      ),
      body: CollectionView<Medication>(
        builder: (context, _) => book.medications.isEmpty
            ? const EmptyState(
                icon: Icons.medication_outlined,
                title: 'The cabinet is empty',
                message:
                    'Add tablets, drops or anything else to keep track of.',
              )
            : Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
                    child: SearchField(
                      controller: _search,
                      hint: 'Search medication',
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  ChoiceChips<_Filter>(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    values: _Filter.values,
                    selected: _filter,
                    labelOf: (f) => f.label,
                    onSelected: (f) => setState(() => _filter = f),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: shown.isEmpty
                        ? EmptyState(
                            icon: Icons.search_off_rounded,
                            title: 'Nothing here',
                            message: 'No medication matches this view.',
                            actionLabel: 'Clear filters',
                            onAction: () => setState(() {
                              _search.clear();
                              _filter = _Filter.all;
                            }),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
                            itemCount: shown.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 10),
                            itemBuilder: (_, i) => _StockCard(
                              medication: shown[i],
                              daysLeft: book.daysLeft(shown[i]),
                            ),
                          ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _StockCard extends StatelessWidget {
  const _StockCard({required this.medication, required this.daysLeft});

  final Medication medication;
  final int? daysLeft;

  @override
  Widget build(BuildContext context) {
    final med = medication;
    final prefs = context.prefs;
    final left = daysLeft;
    final now = DateTime.now();
    final isLow = left != null && left <= prefs.refillDays && !med.isPaused;
    final tone = isLow ? context.colors.error : context.colors.primary;
    final supply = med.hasEnded(now)
        ? 'Course ended'
        : med.isPaused
        ? 'Paused'
        : left == null
        ? '${formatQuantity(med.stock, med.form)} in stock'
        : left == 0
        ? 'Runs out today'
        : 'Lasts $left ${left == 1 ? 'day' : 'days'}';
    return AppCard(
      padding: const EdgeInsets.all(14),
      onTap: () => context.push<void>(MedicationPage(medicationId: med.id)),
      child: Row(
        children: [
          PillArt.of(med, size: 56),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${med.name} ${med.strength}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleMedium,
                ),
                const SizedBox(height: 2),
                Text(
                  [
                    describeRepeat(med),
                    if (med.times.isNotEmpty)
                      med.times.map(prefs.clock).join(', '),
                  ].join('  ·  '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  supply,
                  style: context.text.labelLarge?.copyWith(color: tone),
                ),
              ],
            ),
          ),
          if (isLow)
            FilledButton.tonal(
              style: FilledButton.styleFrom(minimumSize: const Size(64, 42)),
              onPressed: () =>
                  context.sheet<void>((_) => RefillSheet(medication: med)),
              child: const Text('Refill'),
            )
          else
            const Icon(Icons.chevron_right_rounded),
        ],
      ),
    );
  }
}
