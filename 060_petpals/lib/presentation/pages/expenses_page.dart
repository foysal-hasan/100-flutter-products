import 'package:petpals/core/core.dart';

import '../../domain/care.dart';
import '../pet_scope.dart';
import '../widgets/record_sheet.dart';

/// What the family pets cost, by month and by kind.
class ExpensesPage extends StatefulWidget {
  const ExpensesPage({super.key});

  @override
  State<ExpensesPage> createState() => _ExpensesPageState();
}

class _ExpensesPageState extends State<ExpensesPage> {
  String? _petId;

  @override
  Widget build(BuildContext context) {
    final view = context.watchPets();
    final now = DateTime.now();
    final family = view.family;
    final ids = {for (final p in family) p.id};
    final records =
        view.records
            .where(
              (r) =>
                  r.cost > 0 &&
                  ids.contains(r.petId) &&
                  (_petId == null || r.petId == _petId),
            )
            .toList()
          ..sort((a, b) => b.date.compareTo(a.date));
    final months = costsByMonth(records, now);
    final types = costsByType(records, now);
    final year = types.fold<double>(0, (sum, t) => sum + t.cost);
    return Scaffold(
      appBar: AppBar(title: const Text('Expenses')),
      body: records.isEmpty
          ? const EmptyState(
              icon: Icons.savings_outlined,
              title: 'No expenses yet',
              message: 'Add a cost to a record and it shows up here.',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
              children: [
                if (family.length > 1)
                  ChoiceChips<String?>(
                    values: [null, for (final p in family) p.id],
                    selected: _petId,
                    labelOf: (id) =>
                        id == null ? 'Everyone' : view.pet(id)!.name,
                    onSelected: (id) => setState(() => _petId = id),
                  ),
                const SizedBox(height: Gap.lg),
                Text(Fmt.money(year), style: context.text.displaySmall),
                Text(
                  'in the last 12 months, about ${Fmt.money(year / 12)} a month',
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: Gap.lg),
                AppCard(
                  child: BarChart(
                    height: 150,
                    highlight: months.length - 1,
                    format: (v) => v == 0 ? '' : Fmt.money(v, decimals: 0),
                    points: [
                      for (final m in months)
                        ChartPoint(Fmt.pattern('MMM', m.month), m.cost),
                    ],
                  ),
                ),
                const SectionHeader('Where it goes'),
                for (final t in types)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Row(
                      children: [
                        Icon(t.type.icon, size: 20, color: t.type.color),
                        const SizedBox(width: Gap.md),
                        SizedBox(width: 82, child: Text(t.type.label)),
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: LinearProgressIndicator(
                              minHeight: 9,
                              value: t.cost / types.first.cost,
                              color: t.type.color,
                              backgroundColor: t.type.color.withValues(
                                alpha: 0.12,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(
                          width: 78,
                          child: Text(
                            Fmt.money(t.cost),
                            textAlign: TextAlign.end,
                            style: context.text.titleSmall,
                          ),
                        ),
                      ],
                    ),
                  ),
                const SectionHeader('Latest'),
                for (final r in records.take(20))
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(r.title),
                    subtitle: Text(
                      '${view.pet(r.petId)?.name}, ${Fmt.date(r.date)}',
                    ),
                    trailing: Text(
                      Fmt.money(r.cost),
                      style: context.text.titleSmall,
                    ),
                    onTap: () =>
                        showRecordSheet(context, petId: r.petId, editing: r),
                  ),
              ],
            ),
    );
  }
}
