import 'package:velour/core/core.dart';

import '../../domain/look.dart';
import '../../domain/wardrobe.dart';
import '../cubits/preferences_cubit.dart';
import '../house_desk.dart';
import '../widgets/house_widgets.dart';
import '../widgets/look_card.dart';
import '../widgets/product_thumb.dart';
import '../widgets/week_plan.dart';
import 'look_editor_page.dart';
import 'wardrobe_item_page.dart';

enum _View { plan, looks, pieces }

/// What the client owns, combines and plans to wear.
class WardrobePage extends StatefulWidget {
  const WardrobePage({super.key});

  @override
  State<WardrobePage> createState() => _WardrobePageState();
}

class _WardrobePageState extends State<WardrobePage> {
  _View _view = _View.plan;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      titleSpacing: 20,
      title: const Text('Wardrobe'),
      actions: [
        IconButton(
          tooltip: 'New look',
          onPressed: () => context.push<void>(const LookEditorPage()),
          icon: const Icon(Icons.add_rounded),
        ),
        const InboxButton(),
        const SizedBox(width: 8),
      ],
    ),
    body: Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
          child: SizedBox(
            width: double.infinity,
            child: SegmentedButton<_View>(
              showSelectedIcon: false,
              style: segmentStyle(context),
              segments: const [
                ButtonSegment(value: _View.plan, label: Text('This week')),
                ButtonSegment(value: _View.looks, label: Text('Looks')),
                ButtonSegment(value: _View.pieces, label: Text('Pieces')),
              ],
              selected: {_view},
              onSelectionChanged: (views) =>
                  setState(() => _view = views.first),
            ),
          ),
        ),
        Expanded(
          child: switch (_view) {
            _View.plan => const WeekPlan(),
            _View.looks => const _Looks(),
            _View.pieces => const _Pieces(),
          },
        ),
      ],
    ),
  );
}

class _Looks extends StatefulWidget {
  const _Looks();

  @override
  State<_Looks> createState() => _LooksState();
}

class _LooksState extends State<_Looks> {
  Occasion? _occasion;

  @override
  Widget build(BuildContext context) => CollectionView<Look>(
    empty: EmptyState(
      icon: Icons.style_outlined,
      title: 'No looks yet',
      message: 'Combine pieces you own with pieces you are thinking about.',
      actionLabel: 'Build a look',
      onAction: () => context.push<void>(const LookEditorPage()),
    ),
    builder: (context, looks) {
      final shown = looks
          .where((l) => _occasion == null || l.occasion == _occasion)
          .toList();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ChoiceChips<Occasion?>(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            values: const [null, ...Occasion.values],
            selected: _occasion,
            labelOf: (occasion) => occasion?.label ?? 'All',
            onSelected: (occasion) => setState(() => _occasion = occasion),
          ),
          Expanded(
            child: shown.isEmpty
                ? EmptyState(
                    icon: Icons.style_outlined,
                    title: 'Nothing for this occasion',
                    actionLabel: 'Show all looks',
                    onAction: () => setState(() => _occasion = null),
                  )
                : GridView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 240,
                          mainAxisExtent: 252,
                          crossAxisSpacing: 14,
                          mainAxisSpacing: 18,
                        ),
                    itemCount: shown.length,
                    itemBuilder: (context, index) => LookCard(shown[index]),
                  ),
          ),
        ],
      );
    },
  );
}

class _Pieces extends StatelessWidget {
  const _Pieces();

  @override
  Widget build(BuildContext context) {
    final items = watchWardrobe(context);
    if (items.isEmpty) {
      return const EmptyState(
        icon: Icons.checkroom_outlined,
        title: 'Your wardrobe is empty',
        message: 'Pieces you buy or keep from a trial appear here.',
      );
    }
    final idle = context.watch<PreferencesCubit>().state.idleDays;
    final resting = forgotten(
      items,
      DateTime.now(),
      idle: Duration(days: idle),
    );
    final value = items.fold<double>(0, (sum, item) => sum + item.paid);
    final wears = items.fold<int>(0, (sum, item) => sum + item.wears.length);
    final byValue = [...items]
      ..sort((a, b) => a.costPerWear.compareTo(b.costPerWear));
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      children: [
        Text(
          '${items.length} pieces, worn $wears times',
          style: context.text.headlineSmall?.copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '${Fmt.money(value / (wears == 0 ? 1 : wears))} per wear on average',
          style: context.text.bodyLarge?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        if (resting.isNotEmpty) ...[
          ChapterTitle('Not worn for $idle days'),
          for (final item in resting) _PieceRow(item),
        ],
        const ChapterTitle('Best value first'),
        for (final item in byValue) _PieceRow(item),
      ],
    );
  }
}

class _PieceRow extends StatelessWidget {
  const _PieceRow(this.item);

  final WardrobeItem item;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () => context.push<void>(WardrobeItemPage(itemId: item.id)),
    child: Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        spacing: 14,
        children: [
          ProductThumb(
            garmentId: item.line.garmentId,
            colour: item.line.colour,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.line.name, style: context.text.titleSmall),
                Text(
                  item.wears.isEmpty
                      ? 'Never worn'
                      : '${item.wears.length} wears, last '
                            '${Fmt.dayMonth(item.wears.first)}',
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                Fmt.money(item.costPerWear),
                style: context.text.titleMedium,
              ),
              Text('per wear', style: context.text.bodySmall),
            ],
          ),
        ],
      ),
    ),
  );
}
