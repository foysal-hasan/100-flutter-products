import 'package:tickerly/core/core.dart';

import '../../domain/screener.dart';

/// Edits a [Screener]. Pops the new one.
class ScreenerSheet extends StatefulWidget {
  const ScreenerSheet({
    super.key,
    required this.initial,
    required this.sectors,
  });

  final Screener initial;
  final List<String> sectors;

  @override
  State<ScreenerSheet> createState() => _ScreenerSheetState();
}

class _ScreenerSheetState extends State<ScreenerSheet> {
  late final Set<String> _sectors = {...widget.initial.sectors};
  late double? _maxPrice = widget.initial.maxPrice;
  late bool _profitable = widget.initial.onlyProfitable;
  late bool _dividends = widget.initial.onlyDividends;
  late bool _nearLow = widget.initial.nearLow;
  late ScreenerSort _sort = widget.initial.sort;

  @override
  Widget build(BuildContext context) {
    const header = EdgeInsets.only(top: 18, bottom: 8);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text('Screener', style: context.text.titleLarge)),
            TextButton(
              onPressed: () =>
                  context.pop(Screener(query: widget.initial.query)),
              child: const Text('Reset'),
            ),
          ],
        ),
        const SectionHeader('Sort by', padding: header),
        ChoiceChips<ScreenerSort>(
          values: ScreenerSort.values,
          labelOf: (s) => s.label,
          selected: _sort,
          onSelected: (s) => setState(() => _sort = s),
        ),
        const SectionHeader('Sector', padding: header),
        Wrap(
          spacing: Gap.sm,
          children: [
            for (final s in widget.sectors)
              FilterChip(
                label: Text(
                  s,
                  style: TextStyle(
                    color: _sectors.contains(s)
                        ? context.colors.onPrimary
                        : context.colors.onSurface,
                  ),
                ),
                selected: _sectors.contains(s),
                onSelected: (on) =>
                    setState(() => on ? _sectors.add(s) : _sectors.remove(s)),
              ),
          ],
        ),
        const SectionHeader('Price', padding: header),
        ChoiceChips<double?>(
          values: const [null, 50, 100, 200],
          labelOf: (v) =>
              v == null ? 'Any' : 'Up to ${Fmt.money(v, decimals: 0)}',
          selected: _maxPrice,
          onSelected: (v) => setState(() => _maxPrice = v),
        ),
        const SizedBox(height: Gap.sm),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Makes a profit'),
          value: _profitable,
          onChanged: (v) => setState(() => _profitable = v),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Pays a dividend'),
          value: _dividends,
          onChanged: (v) => setState(() => _dividends = v),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Within 10% of its yearly low'),
          value: _nearLow,
          onChanged: (v) => setState(() => _nearLow = v),
        ),
        const SizedBox(height: Gap.md),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: () => context.pop(
              Screener(
                query: widget.initial.query,
                sectors: _sectors,
                maxPrice: _maxPrice,
                onlyProfitable: _profitable,
                onlyDividends: _dividends,
                nearLow: _nearLow,
                sort: _sort,
              ),
            ),
            child: const Text('Show stocks'),
          ),
        ),
      ],
    );
  }
}
