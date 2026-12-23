import 'package:unitly/core/core.dart';

import '../../domain/mixed.dart';
import '../../domain/units.dart';
import '../cubits/settings_cubit.dart';
import '../pages/unit_page.dart';
import 'category_style.dart';

class EveryUnit extends StatelessWidget {
  const EveryUnit({
    super.key,
    required this.category,
    required this.units,
    required this.from,
    required this.value,
  });

  final UnitCategory category;
  final List<Unit> units;
  final Unit from;
  final double value;

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsCubit>().state;
    final mixed = mixedForm(category, from.toBase(value));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader('${settings.format(value)} ${from.symbol} in every unit'),
        Card(
          child: Column(
            children: [
              if (mixed != null) ...[
                ListTile(
                  leading: Icon(category.icon, color: context.colors.primary),
                  title: Text(mixed.label),
                  trailing: Text(mixed.text, style: context.text.titleSmall),
                ),
                const Divider(),
              ],
              for (final unit in units)
                ListTile(
                  dense: true,
                  title: Text(
                    unit.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodyLarge,
                  ),
                  trailing: Text(
                    '${settings.format(convert(value, from, unit))} ${unit.symbol}',
                    style: context.text.titleSmall,
                  ),
                  onTap: () => context.push<void>(
                    UnitPage(category: category, symbol: unit.symbol),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
