import 'package:brewhouse/core/core.dart';

import '../../domain/clock.dart';
import '../../domain/loyalty.dart';
import '../../domain/menu_item.dart';
import '../../domain/pickup_order.dart';
import '../../domain/usual.dart';
import '../actions.dart';
import '../formatting.dart';
import '../widgets/active_order_card.dart';
import '../widgets/coffee_settings.dart';
import '../widgets/drink_art.dart';
import '../widgets/inbox_button.dart';
import '../widgets/stamp_card.dart';
import 'caffeine_page.dart';
import 'item_page.dart';
import 'rewards_page.dart';
import 'stores_page.dart';
import 'usuals_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final now = Clock.now();
    final name = context.select((AccountCubit c) => c.state.user?.name);
    final greeting = switch (now.hour) {
      < 11 => 'Morning',
      < 17 => 'Afternoon',
      _ => 'Evening',
    };
    return Scaffold(
      appBar: AppBar(
        title: Text(
          name == null ? greeting : '$greeting, ${name.split(' ').first}',
        ),
        actions: [
          const InboxButton(),
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push<void>(const CoffeeSettings()),
            icon: const Icon(Icons.person_outline_rounded),
          ),
        ],
      ),
      body: CollectionView<MenuItem>(
        builder: (context, menu) {
          final orders = context.watch<CollectionCubit<PickupOrder>>().items;
          final seasonal = menu.where((m) => m.isSeasonal).firstOrNull;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
            children: [
              const _StoreRow(),
              const ActiveOrderCard(),
              const SizedBox(height: Gap.md),
              if (seasonal != null) _SeasonalHero(seasonal),
              const _Usuals(),
              const SizedBox(height: Gap.xl),
              StampCard(
                balance: Loyalty.balance(orders),
                onTap: () => context.push<void>(const RewardsPage()),
              ),
              const SizedBox(height: Gap.md),
              const CaffeineTile(),
            ],
          );
        },
      ),
    );
  }
}

class _StoreRow extends StatelessWidget {
  const _StoreRow();

  @override
  Widget build(BuildContext context) {
    final store = context.watchStore();
    if (store == null) return const SizedBox.shrink();
    return InkWell(
      onTap: () => context.push<void>(const StoresPage()),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.only(bottom: Gap.md),
        child: Row(
          children: [
            Icon(
              Icons.storefront_rounded,
              size: 18,
              color: context.colors.primary,
            ),
            const SizedBox(width: Gap.sm),
            Expanded(
              child: Row(
                children: [
                  Flexible(
                    child: Text(
                      store.name,
                      style: context.text.titleSmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const Icon(Icons.keyboard_arrow_down_rounded, size: 20),
                ],
              ),
            ),
            Text(
              openLabel(store),
              style: context.text.bodySmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SeasonalHero extends StatelessWidget {
  const _SeasonalHero(this.item);

  final MenuItem item;

  @override
  Widget build(BuildContext context) => Card(
    child: InkWell(
      onTap: () => context.push<void>(ItemPage(item: item)),
      child: SizedBox(
        height: 188,
        child: Row(
          children: [
            Expanded(
              flex: 6,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 16, 8, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'New this winter',
                      style: context.text.labelMedium?.copyWith(
                        color: context.colors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.headlineSmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.note,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.bodyMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      'From ${usd(item.price)}',
                      style: context.text.titleMedium,
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              flex: 5,
              child: SizedBox.expand(child: ItemArt(item, scale: 0.92)),
            ),
          ],
        ),
      ),
    ),
  );
}

class _Usuals extends StatelessWidget {
  const _Usuals();

  @override
  Widget build(BuildContext context) {
    final usuals = context.watch<CollectionCubit<Usual>>().items;
    final menu = context.watch<CollectionCubit<MenuItem>>();
    if (usuals.isEmpty) return const SizedBox.shrink();
    return Column(
      children: [
        SectionHeader(
          'Your usuals',
          actionLabel: 'Manage',
          onAction: () => context.push<void>(const UsualsPage()),
        ),
        SizedBox(
          height: 172,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: usuals.length,
            separatorBuilder: (_, _) => const SizedBox(width: Gap.md),
            itemBuilder: (context, i) {
              final usual = usuals[i];
              final item = menu.byId(usual.itemId);
              return SizedBox(
                width: 142,
                child: AppCard(
                  padding: const EdgeInsets.all(8),
                  onTap: () => context.addUsual(usual),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: item == null
                            ? const Center(child: Icon(Icons.coffee_outlined))
                            : SizedBox.expand(
                                child: ItemArt(
                                  item,
                                  config: usual.config,
                                  radius: 16,
                                ),
                              ),
                      ),
                      const SizedBox(height: Gap.sm),
                      Text(
                        usual.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.titleSmall,
                      ),
                      Text(
                        'Tap to add',
                        style: context.text.bodySmall?.copyWith(
                          color: context.colors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
