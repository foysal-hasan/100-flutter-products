import 'package:unitly/core/core.dart';

import '../../domain/catalog.dart';
import '../../domain/units.dart';
import '../widgets/category_style.dart';
import 'custom_unit_form.dart';
import 'unit_page.dart';

class CustomUnitsPage extends StatelessWidget {
  const CustomUnitsPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('My own units')),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: () => context.push<void>(const CustomUnitFormPage()),
      icon: const Icon(Icons.add_rounded),
      label: const Text('New unit'),
    ),
    body: CollectionView<CustomUnit>(
      empty: const EmptyState(
        icon: Icons.add_box_outlined,
        title: 'No own units yet',
        message:
            'Measure in what you have: a mug, a step, or a box of 14 tiles.',
      ),
      builder: (context, units) => ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        itemCount: units.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, i) {
          final unit = units[i];
          return AppCard(
            onTap: () => context.push<void>(
              UnitPage(category: unit.category, symbol: unit.symbol),
            ),
            child: Row(
              children: [
                CategoryBadge(unit.category),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(unit.name, style: context.text.titleMedium),
                      Text(
                        '1 ${unit.symbol} = ${formatValue(unit.amount)} ${unit.of}',
                        style: context.text.bodyMedium?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded),
              ],
            ),
          );
        },
      ),
    ),
  );
}
