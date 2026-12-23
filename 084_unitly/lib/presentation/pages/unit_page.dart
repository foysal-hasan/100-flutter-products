import 'package:unitly/core/core.dart';

import '../../domain/catalog.dart';
import '../../domain/units.dart';
import '../cubits/settings_cubit.dart';
import '../widgets/category_style.dart';
import 'converter_page.dart';
import 'custom_unit_form.dart';

/// What one unit is, and what it is worth in every other.
class UnitPage extends StatelessWidget {
  const UnitPage({super.key, required this.category, required this.symbol});

  final UnitCategory category;
  final String symbol;

  static String _definition(UnitCategory category, Unit unit) {
    final base = category.units.first;
    if (unit.isInverse) {
      return 'A lower number means less fuel. It runs opposite to miles per '
          'gallon.';
    }
    if (unit.offset != 0) {
      return 'The scale starts at a different zero, so conversions add as well '
          'as multiply.';
    }
    final worth = convert(1, unit, base);
    return worth == 1
        ? 'The unit all others in ${category.label} are measured against.'
        : 'One ${unit.name.toLowerCase()} is ${formatValue(worth)} '
              '${base.symbol}.';
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.watchCatalog();
    final unit = catalog.find(category, symbol);
    if (unit == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.straighten_rounded,
          title: 'Unit removed',
        ),
      );
    }
    final settings = context.watch<SettingsCubit>().state;
    final custom = context
        .watch<CollectionCubit<CustomUnit>>()
        .items
        .where((u) => u.category == category && u.symbol == symbol)
        .firstOrNull;
    final others = settings
        .ordered(catalog.unitsOf(category))
        .where((u) => u.symbol != symbol);
    return Scaffold(
      appBar: AppBar(
        title: Text(unit.name),
        actions: [
          if (custom != null)
            IconButton(
              tooltip: 'Edit unit',
              onPressed: () =>
                  context.push<void>(CustomUnitFormPage(unit: custom)),
              icon: const Icon(Icons.edit_outlined),
            ),
          const SizedBox(width: 4),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          ArtTile(
            color: category.tone,
            seed: category.index,
            radius: 20,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(category.icon, color: Colors.white),
                  const SizedBox(height: 20),
                  Text(
                    unit.symbol,
                    style: context.text.displaySmall?.copyWith(
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _definition(category, unit),
                    style: context.text.bodyLarge?.copyWith(
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SectionHeader('1 ${unit.symbol} is'),
          Card(
            child: Column(
              children: [
                for (final other in others)
                  ListTile(
                    title: Text(
                      '${settings.format(convert(1, unit, other))} ${other.symbol}',
                      style: context.text.titleMedium,
                    ),
                    subtitle: Text(other.name),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.push<void>(
                      ConverterPage(
                        category: category,
                        from: unit.symbol,
                        to: other.symbol,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
