import 'package:brewhouse/core/core.dart';

import '../../domain/clock.dart';
import '../../domain/menu_item.dart';
import '../../domain/pickup_order.dart';
import '../../domain/store.dart';
import '../actions.dart';
import '../cubits/preferences_cubit.dart';
import '../formatting.dart';
import '../widgets/option_row.dart';
import '../widgets/store_map.dart';

class StorePage extends StatelessWidget {
  const StorePage({super.key, required this.id});

  final String id;

  static String _hours((int, int) hours) {
    String time(int minute) =>
        Fmt.time(DateTime(2000, 1, 1, minute ~/ 60, minute % 60));
    return hours.$1 == hours.$2
        ? 'Closed'
        : '${time(hours.$1)} to ${time(hours.$2)}';
  }

  @override
  Widget build(BuildContext context) {
    final store = context.select((CollectionCubit<Store> c) => c.byId(id));
    if (store == null) return Scaffold(appBar: AppBar());
    final now = Clock.now();
    final selected = context.watchStore()?.id == id;
    final visits = context
        .watch<CollectionCubit<PickupOrder>>()
        .items
        .where((o) => o.storeId == id && o.cancelledAt == null)
        .length;
    final soldOut = context
        .watch<CollectionCubit<MenuItem>>()
        .items
        .where((m) => m.soldOutAt.contains(id))
        .map((m) => m.name)
        .toList();
    return Scaffold(
      appBar: AppBar(title: Text(store.name)),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: FilledButton(
          onPressed: selected
              ? null
              : () {
                  context.read<PreferencesCubit>().setStore(id);
                  context.toast('Picking up at ${store.name}');
                },
          child: Text(selected ? 'Your pickup store' : 'Pick up here'),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
        children: [
          StoreMap(stores: [store], selectedId: id, height: 170),
          const SizedBox(height: Gap.lg),
          Text(store.about, style: context.text.bodyLarge),
          const SizedBox(height: Gap.lg),
          Row(
            spacing: Gap.md,
            children: [
              Expanded(
                child: StatTile(
                  label: 'In the queue',
                  value: store.isOpenAt(now) ? '${store.queue}' : '-',
                ),
              ),
              Expanded(
                child: StatTile(
                  label: 'Wait',
                  value: store.isOpenAt(now)
                      ? '${store.prepMinutes(1)} min'
                      : '-',
                ),
              ),
              Expanded(
                child: StatTile(label: 'Your visits', value: '$visits'),
              ),
            ],
          ),
          const SizedBox(height: Gap.md),
          OptionGroupCard(
            children: [
              OptionRow(
                icon: Icons.schedule_rounded,
                title: openLabel(store),
                subtitle:
                    'Mon to Fri ${_hours(store.weekdayHours)}\n'
                    'Sat and Sun ${_hours(store.weekendHours)}',
              ),
              OptionRow(
                icon: Icons.place_outlined,
                title: store.street,
                subtitle: '${store.distanceKm} km away',
              ),
              if (soldOut.isNotEmpty)
                OptionRow(
                  icon: Icons.info_outline_rounded,
                  title: 'Sold out today',
                  subtitle: soldOut.join(', '),
                ),
            ],
          ),
          const SizedBox(height: Gap.lg),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [for (final a in store.amenities) Pill(a)],
          ),
        ],
      ),
    );
  }
}
