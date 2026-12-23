import 'package:solemate/core/core.dart';

import '../../domain/drop.dart';
import '../../domain/fit_profile.dart';
import '../../domain/sneaker.dart';
import '../../domain/sneaker_filter.dart';
import '../cubits/preferences_cubit.dart';
import '../widgets/drop_card.dart';
import '../widgets/inbox_button.dart';
import '../widgets/shoe_art.dart';
import '../widgets/sneaker_card.dart';
import 'catalog_page.dart';
import 'fit_page.dart';

class ShopPage extends StatelessWidget {
  const ShopPage({super.key});

  void _openCatalog(BuildContext context, SneakerFilter filter) =>
      context.push<void>(CatalogPage(initial: filter));

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      titleSpacing: 20,
      title: Text('solemate.', style: context.text.headlineSmall),
      actions: const [InboxButton(), SizedBox(width: 10)],
    ),
    body: CollectionView<Sneaker>(
      builder: (context, all) {
        final now = DateTime.now();
        final shoes = all.where((s) => !s.isDropOnly).toList();
        final profile = context
            .watch<CollectionCubit<FitProfile>>()
            .items
            .firstOrNull;
        final reduced = shoes.where((s) => s.isReduced).toList();
        final inSize = profile == null
            ? const <Sneaker>[]
            : shoes
                  .where((s) => s.availableAt(profile.sizeFor(s.fit), now) > 0)
                  .take(8)
                  .toList();
        final drop = _headline(
          context.watch<CollectionCubit<Drop>>().items,
          now,
        );
        return ListView(
          padding: const EdgeInsets.only(top: 4, bottom: 28),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _SearchBar(
                onTap: () => _openCatalog(context, const SneakerFilter()),
              ),
            ),
            if (drop != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: DropHeroCard(drop),
              ),
            _Header(
              profile == null
                  ? 'Find your size'
                  : 'In your size, ${context.sizes.format(profile.baseSize)}',
              actionLabel: profile == null ? null : 'Adjust',
              onAction: () => context.push<void>(const FitPage()),
            ),
            if (profile == null)
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: _MeasureCard(),
              )
            else
              SneakerRail(inSize),
            const _Header('Shop by terrain'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _Categories(
                shoes: shoes,
                onSelected: (category) =>
                    _openCatalog(context, SneakerFilter(category: category)),
              ),
            ),
            if (reduced.isNotEmpty) ...[
              _Header(
                'Reduced',
                actionLabel: 'See all',
                onAction: () => _openCatalog(
                  context,
                  const SneakerFilter(onlyReduced: true),
                ),
              ),
              SneakerRail(reduced),
            ],
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
              child: OutlinedButton(
                onPressed: () => _openCatalog(context, const SneakerFilter()),
                child: Text('Browse all ${shoes.length} pairs'),
              ),
            ),
          ],
        );
      },
    ),
  );

  /// The open drop closing first, else the next one to open.
  static Drop? _headline(List<Drop> drops, DateTime now) {
    int rank(Drop d) => d.phaseAt(now) == DropPhase.open ? 0 : 1;
    final current =
        drops.where((d) => d.phaseAt(now) != DropPhase.closed).toList()
          ..sort((a, b) {
            final byPhase = rank(a).compareTo(rank(b));
            return byPhase != 0
                ? byPhase
                : a.nextMoment(now)!.compareTo(b.nextMoment(now)!);
          });
    return current.firstOrNull;
  }
}

class _Header extends StatelessWidget {
  const _Header(this.title, {this.actionLabel, this.onAction});

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => SectionHeader(
    title,
    actionLabel: actionLabel,
    onAction: onAction,
    padding: const EdgeInsets.fromLTRB(20, 26, 14, 12),
  );
}

class _SearchBar extends StatelessWidget {
  const _SearchBar({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
    onTap: onTap,
    child: Row(
      spacing: 10,
      children: [
        Icon(Icons.search_rounded, color: context.colors.onSurfaceVariant),
        Expanded(
          child: Text(
            'Search model, brand or colour',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ),
      ],
    ),
  );
}

class _MeasureCard extends StatelessWidget {
  const _MeasureCard();

  @override
  Widget build(BuildContext context) => AppCard(
    onTap: () => context.push<void>(const FitPage()),
    child: Row(
      spacing: Gap.md,
      children: [
        Icon(Icons.straighten_rounded, color: context.colors.primary),
        const Expanded(
          child: Text('Measure your foot once and see only pairs that fit.'),
        ),
        const Icon(Icons.chevron_right_rounded),
      ],
    ),
  );
}

class _Categories extends StatelessWidget {
  const _Categories({required this.shoes, required this.onSelected});

  final List<Sneaker> shoes;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final names = {for (final shoe in shoes) shoe.category}.toList();
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisExtent: 96,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: names.length,
      itemBuilder: (context, index) {
        final inCategory = shoes
            .where((s) => s.category == names[index])
            .toList();
        final sample = inCategory.last;
        return Card(
          color: Color.alphaBlend(
            Color(sample.colorValue).withValues(alpha: 0.14),
            context.colors.surfaceContainerLow,
          ),
          child: InkWell(
            onTap: () => onSelected(names[index]),
            child: Stack(
              children: [
                Positioned(
                  right: -18,
                  bottom: -6,
                  width: 112,
                  child: ShoeArt(sample, tilt: -0.3),
                ),
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(names[index], style: context.text.titleSmall),
                      Text(
                        '${inCategory.length} pairs',
                        style: context.text.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
