import 'package:flutter/services.dart';
import 'package:campnest/core/core.dart';

import '../../domain/booking.dart';
import '../../domain/packing.dart';
import '../widgets/bits.dart';
import '../widgets/meal_sheet.dart';

/// Meals per camp day and the shopping list derived from them.
class MealsPage extends StatefulWidget {
  const MealsPage({super.key, required this.booking});

  final Booking booking;

  @override
  State<MealsPage> createState() => _MealsPageState();
}

class _MealsPageState extends State<MealsPage> {
  bool _shopping = false;

  /// No breakfast before arrival, only breakfast on the last day.
  List<MealSlot> _slots(int day) => day == 0
      ? const [MealSlot.dinner]
      : day == widget.booking.dates.nights
      ? const [MealSlot.breakfast]
      : MealSlot.values;

  Future<void> _copy(List<(String, int)> items) async {
    await Clipboard.setData(
      ClipboardData(
        text: [
          for (final (name, count) in items)
            count > 1 ? '- $name x$count' : '- $name',
        ].join('\n'),
      ),
    );
    if (mounted) context.toast('Shopping list copied');
  }

  @override
  Widget build(BuildContext context) {
    final meals = context
        .watch<CollectionCubit<Meal>>()
        .items
        .where((m) => m.bookingId == widget.booking.id)
        .toList();
    final list = shoppingList(meals);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Camp kitchen'),
        actions: [
          if (_shopping && list.isNotEmpty)
            IconButton(
              tooltip: 'Copy shopping list',
              onPressed: () => _copy(list),
              icon: const Icon(Icons.copy_rounded),
            ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<bool>(
                showSelectedIcon: false,
                segments: [
                  const ButtonSegment(value: false, label: Text('Meals')),
                  ButtonSegment(
                    value: true,
                    label: Text('Shopping, ${list.length}'),
                  ),
                ],
                selected: {_shopping},
                onSelectionChanged: (v) => setState(() => _shopping = v.first),
              ),
            ),
          ),
          Expanded(
            child: _shopping ? _ShoppingList(items: list) : _plan(meals),
          ),
        ],
      ),
    );
  }

  Widget _plan(List<Meal> meals) => ListView(
    padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
    children: [
      for (var day = 0; day <= widget.booking.dates.nights; day++) ...[
        SectionHeader(
          Fmt.weekday(
            DateTime(
              widget.booking.dates.start.year,
              widget.booking.dates.start.month,
              widget.booking.dates.start.day + day,
            ),
          ),
          padding: const EdgeInsets.only(top: 14, bottom: 8),
        ),
        Card(
          child: Column(
            children: [
              for (final slot in _slots(day))
                _MealRow(
                  slot: slot,
                  meal: meals
                      .where((m) => m.day == day && m.slot == slot)
                      .firstOrNull,
                  onTap: (meal) => context.sheet<void>(
                    (_) => MealSheet(
                      bookingId: widget.booking.id,
                      day: day,
                      slot: slot,
                      existing: meal,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    ],
  );
}

class _MealRow extends StatelessWidget {
  const _MealRow({required this.slot, required this.meal, required this.onTap});

  final MealSlot slot;
  final Meal? meal;
  final ValueChanged<Meal?> onTap;

  @override
  Widget build(BuildContext context) {
    final (icon, label) = switch (slot) {
      MealSlot.breakfast => (Icons.egg_alt_outlined, 'Breakfast'),
      MealSlot.lunch => (Icons.lunch_dining_outlined, 'Lunch'),
      MealSlot.dinner => (Icons.outdoor_grill_outlined, 'Dinner'),
    };
    return RowTile(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      leading: IconBadge(icon, color: context.colors.primary, size: 40),
      title: meal?.name ?? 'Add ${label.toLowerCase()}',
      subtitle: meal == null
          ? label
          : meal!.ingredients.isEmpty
          ? label
          : meal!.ingredients.join(', '),
      trailing: Icon(
        meal == null ? Icons.add_rounded : Icons.chevron_right_rounded,
      ),
      onTap: () => onTap(meal),
    );
  }
}

class _ShoppingList extends StatelessWidget {
  const _ShoppingList({required this.items});

  final List<(String, int)> items;

  @override
  Widget build(BuildContext context) => items.isEmpty
      ? const EmptyState(
          icon: Icons.shopping_basket_outlined,
          title: 'Nothing to buy',
          message: 'Add ingredients to your meals and they collect here.',
        )
      : ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
          children: [
            AppCard(
              child: Column(
                children: [
                  for (final (name, count) in items)
                    InfoRow(name, count > 1 ? 'for $count meals' : ''),
                ],
              ),
            ),
          ],
        );
}
