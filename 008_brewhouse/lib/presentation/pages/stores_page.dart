import 'package:brewhouse/core/core.dart';

import '../../domain/clock.dart';
import '../../domain/store.dart';
import '../actions.dart';
import '../cubits/preferences_cubit.dart';
import '../formatting.dart';
import '../widgets/store_map.dart';
import 'store_page.dart';

class StoresPage extends StatefulWidget {
  const StoresPage({super.key});

  @override
  State<StoresPage> createState() => _StoresPageState();
}

class _StoresPageState extends State<StoresPage> {
  bool _openNow = false;

  @override
  Widget build(BuildContext context) {
    final selected = context.watchStore();
    return Scaffold(
      appBar: AppBar(title: const Text('Stores')),
      body: CollectionView<Store>(
        builder: (context, all) {
          final now = Clock.now();
          final stores = all.where((s) => !_openNow || s.isOpenAt(now)).toList()
            ..sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
            children: [
              StoreMap(stores: stores, selectedId: selected?.id),
              const SizedBox(height: Gap.sm),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Open now'),
                value: _openNow,
                onChanged: (v) => setState(() => _openNow = v),
              ),
              if (stores.isEmpty)
                const EmptyState(
                  icon: Icons.nightlight_round,
                  title: 'Everyone is asleep',
                  message: 'You can still order for the next opening.',
                ),
              for (final store in stores)
                Padding(
                  padding: const EdgeInsets.only(bottom: Gap.md),
                  child: _StoreCard(
                    store: store,
                    selected: store.id == selected?.id,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _StoreCard extends StatelessWidget {
  const _StoreCard({required this.store, required this.selected});

  final Store store;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final muted = context.text.bodySmall?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    final open = store.isOpenAt(Clock.now());
    return AppCard(
      onTap: () => context.push<void>(StorePage(id: store.id)),
      child: Row(
        spacing: Gap.md,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(store.name, style: context.text.titleMedium),
                Text('${store.street}, ${store.distanceKm} km', style: muted),
                Text(
                  open
                      ? '${openLabel(store)}, about '
                            '${store.prepMinutes(1)} min'
                      : openLabel(store),
                  style: muted?.copyWith(
                    color: open ? const Color(0xFF3C8D5A) : null,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          selected
              ? const Pill('Selected', icon: Icons.check_rounded)
              : OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(64, 40),
                  ),
                  onPressed: () =>
                      context.read<PreferencesCubit>().setStore(store.id),
                  child: const Text('Select'),
                ),
        ],
      ),
    );
  }
}
