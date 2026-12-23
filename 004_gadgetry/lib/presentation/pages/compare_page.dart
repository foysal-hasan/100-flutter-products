import 'package:gadgetry/core/core.dart';

import '../../domain/gadget.dart';
import '../../domain/matching.dart';
import '../cubits/preferences_cubit.dart';
import '../widgets/device_art.dart';
import '../widgets/store_widgets.dart';
import 'gadget_page.dart';

/// Up to three devices of one category, side by side.
class ComparePage extends StatefulWidget {
  const ComparePage({super.key});

  @override
  State<ComparePage> createState() => _ComparePageState();
}

class _ComparePageState extends State<ComparePage> {
  bool _onlyDifferences = false;

  @override
  Widget build(BuildContext context) {
    final preferences = context.watch<PreferencesCubit>();
    final gadgets = context.watch<CollectionCubit<Gadget>>();
    final picked = preferences.state.compared
        .map(gadgets.byId)
        .nonNulls
        .toList();
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: const Text('Compare'),
        actions: [
          if (picked.isNotEmpty)
            TextButton(
              onPressed: preferences.clearCompared,
              child: const Text('Clear'),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: picked.length < 2
          ? _Pick(picked.firstOrNull, gadgets.items)
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 10,
                  children: [
                    for (final gadget in picked)
                      Expanded(child: _Contender(gadget)),
                  ],
                ),
                const SizedBox(height: Gap.lg),
                _Verdict(picked),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Only show differences'),
                  value: _onlyDifferences,
                  onChanged: (value) =>
                      setState(() => _onlyDifferences = value),
                ),
                for (final row in compareSpecs(picked))
                  if (!_onlyDifferences || !row.isSame) _ComparisonRow(row),
              ],
            ),
    );
  }
}

/// Guides the shopper to a second device of the same category.
class _Pick extends StatelessWidget {
  const _Pick(this.first, this.all);

  final Gadget? first;
  final List<Gadget> all;

  @override
  Widget build(BuildContext context) {
    final options = first == null
        ? const <Gadget>[]
        : all
              .where((g) => g.category == first!.category && g.id != first!.id)
              .toList();
    if (options.isEmpty) {
      return EmptyState(
        icon: Icons.table_chart_outlined,
        title: 'Put two devices side by side',
        message:
            'Tap the plus on any phone, laptop or pair of headphones. We '
            'mark the better value in every row.',
        actionLabel: 'Go to store',
        onAction: () => AppShell.goTo(context, 0),
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        Text('Compare ${first!.name} with', style: context.text.titleLarge),
        const SizedBox(height: Gap.md),
        for (final gadget in options)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: AppCard(
              padding: const EdgeInsets.all(10),
              onTap: () =>
                  context.read<PreferencesCubit>().toggleCompared(gadget.id),
              child: Row(
                spacing: Gap.md,
                children: [
                  ProductThumb(gadgetId: gadget.id),
                  Expanded(
                    child: Text(gadget.name, style: context.text.titleMedium),
                  ),
                  const Icon(Icons.add_rounded),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _Contender extends StatelessWidget {
  const _Contender(this.gadget);

  final Gadget gadget;

  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(10),
    onTap: () => context.push<void>(GadgetPage(gadgetId: gadget.id)),
    child: Column(
      children: [
        SizedBox(
          height: 104,
          child: Stack(
            fit: StackFit.expand,
            children: [
              DeviceStage.of(gadget, padding: 10),
              Positioned(
                right: 0,
                top: 0,
                child: IconButton(
                  tooltip: 'Remove ${gadget.name}',
                  visualDensity: VisualDensity.compact,
                  onPressed: () => context
                      .read<PreferencesCubit>()
                      .toggleCompared(gadget.id),
                  icon: const Icon(Icons.close_rounded, size: 18),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: Gap.sm),
        Text(
          gadget.name,
          maxLines: 2,
          textAlign: TextAlign.center,
          overflow: TextOverflow.ellipsis,
          style: context.text.titleSmall,
        ),
      ],
    ),
  );
}

class _Verdict extends StatelessWidget {
  const _Verdict(this.picked);

  final List<Gadget> picked;

  @override
  Widget build(BuildContext context) {
    final all = context.watch<CollectionCubit<Gadget>>().items;
    final priorities = context.watch<PreferencesCubit>().state.priorities;
    if (priorities.isEmpty) {
      return const AppCard(
        child: Text('Choose what matters in the store to get a verdict here.'),
      );
    }
    final scores = {
      for (final gadget in picked) gadget: matchScore(gadget, all, priorities)!,
    };
    final best = picked.reduce((a, b) => scores[b]! > scores[a]! ? b : a);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 10,
        children: [
          Text('${best.name} suits you best', style: context.text.titleMedium),
          for (final MapEntry(key: gadget, value: score) in scores.entries)
            Row(
              spacing: Gap.md,
              children: [
                SizedBox(
                  width: 112,
                  child: Text(
                    gadget.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodyMedium,
                  ),
                ),
                Expanded(
                  child: LinearProgressIndicator(
                    value: score / 100,
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(2),
                    color: gadget == best
                        ? context.colors.primary
                        : context.colors.onSurfaceVariant,
                    backgroundColor: context.colors.outlineVariant,
                  ),
                ),
                Text('$score%', style: context.text.titleSmall),
              ],
            ),
          Text(
            'Weighted for ${priorities.map((t) => t.label.toLowerCase()).join(' and ')}',
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _ComparisonRow extends StatelessWidget {
  const _ComparisonRow(this.row);

  final SpecRow row;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      border: Border(top: BorderSide(color: context.colors.outlineVariant)),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [
          Text(
            row.label,
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 10,
            children: [
              for (final (i, value) in row.values.indexed)
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      text: value,
                      children: [
                        if (row.winners.contains(i))
                          WidgetSpan(
                            alignment: PlaceholderAlignment.middle,
                            child: Padding(
                              padding: const EdgeInsets.only(left: 4),
                              child: Icon(
                                Icons.check_circle_rounded,
                                size: 15,
                                color: goodColor(context),
                              ),
                            ),
                          ),
                      ],
                    ),
                    style: context.text.titleSmall?.copyWith(
                      color: row.winners.contains(i)
                          ? goodColor(context)
                          : null,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    ),
  );
}
