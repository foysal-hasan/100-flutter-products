import 'package:gadgetry/core/core.dart';

import '../../domain/gadget.dart';
import '../../domain/matching.dart';
import '../cubits/preferences_cubit.dart';
import '../widgets/gadget_tile.dart';
import '../widgets/refine_sheet.dart';
import '../widgets/store_widgets.dart';

IconData categoryIcon(String? category) => switch (category) {
  'Phones' => Icons.smartphone_rounded,
  'Laptops' => Icons.laptop_mac_rounded,
  'Audio' => Icons.headphones_rounded,
  'Wearables' => Icons.watch_rounded,
  'Cameras' => Icons.photo_camera_outlined,
  Gadget.accessories => Icons.cable_rounded,
  _ => Icons.apps_rounded,
};

class StorePage extends StatefulWidget {
  const StorePage({super.key});

  @override
  State<StorePage> createState() => _StorePageState();
}

class _StorePageState extends State<StorePage> {
  final _query = TextEditingController();
  String? _category;
  Refinement _refinement = const Refinement();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  Future<void> _refine() async {
    final next = await context.sheet<Refinement>(
      (_) => RefineSheet(initial: _refinement),
    );
    if (next != null && mounted) setState(() => _refinement = next);
  }

  void _clear() {
    _query.clear();
    setState(() {
      _category = null;
      _refinement = const Refinement();
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      titleSpacing: 16,
      title: const Text('gadgetry_'),
      actions: const [InboxButton(), SizedBox(width: 8)],
    ),
    body: CollectionView<Gadget>(
      builder: (context, gadgets) {
        final priorities = context.watch<PreferencesCubit>().state.priorities;
        final results = browse(
          gadgets,
          query: _query.text,
          category: _category,
          sort: _refinement.sort,
          maxPrice: _refinement.maxPrice,
          priorities: priorities,
        );
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 8, 12),
              child: Row(
                children: [
                  Expanded(
                    child: SearchField(
                      controller: _query,
                      hint: 'Search devices',
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  Badge(
                    isLabelVisible: _refinement != const Refinement(),
                    child: IconButton(
                      tooltip: 'Sort and refine',
                      onPressed: _refine,
                      icon: const Icon(Icons.tune_rounded),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: 84,
                    child: ListView(
                      children: [
                        for (final name in {
                          null,
                          for (final g in gadgets) g.category,
                        })
                          _RailItem(
                            name,
                            isSelected: name == _category,
                            onTap: () => setState(() => _category = name),
                          ),
                      ],
                    ),
                  ),
                  const VerticalDivider(width: 1),
                  Expanded(
                    child: results.isEmpty
                        ? EmptyState(
                            icon: Icons.search_off_rounded,
                            title: 'No devices found',
                            actionLabel: 'Clear filters',
                            onAction: _clear,
                          )
                        : ListView.separated(
                            keyboardDismissBehavior:
                                ScrollViewKeyboardDismissBehavior.onDrag,
                            padding: const EdgeInsets.fromLTRB(14, 12, 14, 24),
                            itemCount: results.length + 1,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 12),
                            itemBuilder: (context, index) => index == 0
                                ? _Priorities(
                                    priorities,
                                    isActive:
                                        _refinement.sort == GadgetSort.match,
                                    onTap: _refine,
                                  )
                                : GadgetTile(
                                    results[index - 1],
                                    match: matchScore(
                                      results[index - 1],
                                      gadgets,
                                      priorities,
                                    ),
                                  ),
                          ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    ),
  );
}

class _Priorities extends StatelessWidget {
  const _Priorities(
    this.priorities, {
    required this.isActive,
    required this.onTap,
  });

  final Set<Trait> priorities;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(8),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Text.rich(
        TextSpan(
          text: priorities.isEmpty
              ? 'Tell us what matters to you'
              : isActive
              ? 'Ranked for '
              : 'You care about ',
          children: [
            TextSpan(
              text: priorities.map((t) => t.label.toLowerCase()).join(' and '),
              style: TextStyle(
                color: context.colors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        style: context.text.bodyMedium,
      ),
    ),
  );
}

class _RailItem extends StatelessWidget {
  const _RailItem(this.name, {required this.isSelected, required this.onTap});

  final String? name;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tone = isSelected
        ? context.colors.primary
        : context.colors.onSurfaceVariant;
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
        decoration: BoxDecoration(
          color: isSelected ? tone.withValues(alpha: 0.10) : null,
          border: Border(
            left: BorderSide(
              width: 3,
              color: isSelected ? tone : Colors.transparent,
            ),
          ),
        ),
        child: Column(
          spacing: 6,
          children: [
            Icon(categoryIcon(name), color: tone),
            Text(
              name ?? 'All',
              maxLines: 1,
              overflow: TextOverflow.fade,
              softWrap: false,
              style: context.text.labelSmall?.copyWith(color: tone),
            ),
          ],
        ),
      ),
    );
  }
}
