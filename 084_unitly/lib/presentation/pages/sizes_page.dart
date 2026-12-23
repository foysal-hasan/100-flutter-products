import 'package:unitly/core/core.dart';

import '../../domain/sizes.dart';
import '../cubits/settings_cubit.dart';

/// Shoe, clothing and ring sizes by region. Tapping a row marks it as mine.
class SizesPage extends StatefulWidget {
  const SizesPage({super.key});

  @override
  State<SizesPage> createState() => _SizesPageState();
}

class _SizesPageState extends State<SizesPage> {
  SizeChart _chart = SizeChart.womenShoes;

  void _toggle(int row) {
    final cubit = context.read<SettingsCubit>();
    final sizes = {...cubit.state.sizes};
    sizes[_chart.name] == row
        ? sizes.remove(_chart.name)
        : sizes[_chart.name] = row;
    cubit.save(cubit.state.copyWith(sizes: sizes));
  }

  @override
  Widget build(BuildContext context) {
    final mine = context.select(
      (SettingsCubit c) => c.state.sizes[_chart.name],
    );
    final onPrimary = context.colors.onPrimary;
    return Scaffold(
      appBar: AppBar(title: const Text('Sizes')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          ChoiceChips<SizeChart>(
            values: SizeChart.values,
            selected: _chart,
            labelOf: (c) => c.label,
            onSelected: (c) => setState(() => _chart = c),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (mine != null) ...[
                  AppCard(
                    color: context.colors.primary,
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Your size',
                          style: context.text.bodyLarge?.copyWith(
                            color: onPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            for (final (i, region) in _chart.regions.indexed)
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _chart.rows[mine][i],
                                      style: context.text.headlineSmall
                                          ?.copyWith(color: onPrimary),
                                    ),
                                    Text(
                                      region,
                                      style: context.text.bodySmall?.copyWith(
                                        color: onPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                Card(
                  child: Column(
                    children: [
                      _SizeRow(_chart.regions, isHead: true),
                      for (final (i, row) in _chart.rows.indexed) ...[
                        const Divider(),
                        InkWell(
                          onTap: () => _toggle(i),
                          child: _SizeRow(row, isMine: i == mine),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  mine == null
                      ? 'Tap a row to save it as your size. Brands differ, so '
                            'check their own chart too.'
                      : 'Brands differ, so check their own chart too.',
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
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

class _SizeRow extends StatelessWidget {
  const _SizeRow(this.cells, {this.isHead = false, this.isMine = false});

  final List<String> cells;
  final bool isHead;
  final bool isMine;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: isMine
        ? context.colors.primary.withValues(alpha: 0.12)
        : Colors.transparent,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      child: Row(
        children: [
          for (final cell in cells)
            Expanded(
              child: Text(
                cell,
                style: isHead
                    ? context.text.titleSmall?.copyWith(
                        color: context.colors.primary,
                      )
                    : context.text.bodyLarge?.copyWith(
                        fontWeight: isMine ? FontWeight.w700 : null,
                      ),
              ),
            ),
        ],
      ),
    ),
  );
}
