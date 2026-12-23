import 'package:unitly/core/core.dart';

import '../../domain/catalog.dart';
import '../../domain/mixed.dart';
import '../../domain/query.dart';
import '../../domain/units.dart';
import '../cubits/settings_cubit.dart';
import '../pages/converter_page.dart';

/// Answer to a typed conversion: the named target, or every unit.
class QueryResult extends StatelessWidget {
  const QueryResult({super.key, required this.query, required this.catalog});

  final UnitQuery query;
  final Catalog catalog;

  void _open(BuildContext context, Unit to) => context.push<void>(
    ConverterPage(
      category: query.category,
      from: query.from.symbol,
      to: to.symbol,
      value: query.value,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsCubit>().state;
    final target = query.to;
    final others = settings
        .ordered(catalog.unitsOf(query.category))
        .where((u) => !identical(u, query.from) && !identical(u, target))
        .toList();
    final mixed = mixedForm(query.category, query.from.toBase(query.value));
    String shown(Unit unit) =>
        settings.format(convert(query.value, query.from, unit));
    final onPrimary = context.colors.onPrimary;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (target != null)
          AppCard(
            color: context.colors.primary,
            padding: const EdgeInsets.all(18),
            onTap: () => _open(context, target),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${query.source} is',
                  style: context.text.bodyLarge?.copyWith(color: onPrimary),
                ),
                SizedBox(
                  width: double.infinity,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      '${shown(target)} ${target.symbol}',
                      style: context.text.displaySmall?.copyWith(
                        color: onPrimary,
                      ),
                    ),
                  ),
                ),
                Text(
                  target.name,
                  style: context.text.bodyMedium?.copyWith(color: onPrimary),
                ),
              ],
            ),
          ),
        SectionHeader(target == null ? '${query.source} is' : 'Also'),
        Card(
          child: Column(
            children: [
              if (mixed != null)
                ListTile(
                  title: Text(mixed.label),
                  trailing: Text(mixed.text, style: context.text.titleSmall),
                ),
              for (final unit in others)
                ListTile(
                  title: Text(unit.name),
                  trailing: Text(
                    '${shown(unit)} ${unit.symbol}',
                    style: context.text.titleSmall,
                  ),
                  onTap: () => _open(context, unit),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
