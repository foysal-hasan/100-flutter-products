import 'package:flutter/services.dart';
import 'package:packlight/core/core.dart';

import '../../domain/checks.dart';
import '../../domain/gear.dart';
import '../../domain/trip.dart';
import '../cubits/preferences_cubit.dart';
import '../pack_context.dart';
import '../widgets/item_tile.dart';
import '../widgets/trip_header.dart';
import 'item_page.dart';
import 'pack_mode_page.dart';
import 'review_page.dart';
import 'trip_form_page.dart';

enum _TripAction { edit, group, template, share, goHome, delete }

class TripPage extends StatefulWidget {
  const TripPage({super.key, required this.tripId});

  final String tripId;

  @override
  State<TripPage> createState() => _TripPageState();
}

class _TripPageState extends State<TripPage> {
  bool _onlyOpen = false;

  Future<void> _run(_TripAction action, Trip trip) async {
    final trips = context.read<TripCubit>();
    switch (action) {
      case _TripAction.edit:
        await context.push<void>(TripFormPage(trip: trip));
      case _TripAction.group:
        final prefs = context.read<PreferencesCubit>();
        prefs.setGroupByBag(!prefs.state.groupByBag);
      case _TripAction.template:
        final saved = await context.read<TemplateCubit>().add(
          PackTemplate(
            id: newId(),
            name: trip.name,
            type: trip.type,
            summary: 'From ${trip.name}, ${plural(trip.nights, 'night')}',
            items: [for (final i in trip.items) i.fresh(id: newId())],
          ),
        );
        if (saved && mounted) context.toast('Saved under Templates');
      case _TripAction.share:
        await Clipboard.setData(ClipboardData(text: shareText(trip)));
        if (mounted) context.toast('List copied');
      case _TripAction.goHome:
        await context.applyFix(
          trip,
          trip.startReturn(),
          'Ticks cleared for the way home',
        );
      case _TripAction.delete:
        context
          ..undoable('${trip.name} deleted', () => trips.add(trip))
          ..pop<void>();
        await trips.remove(trip.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final trip = context.watchTrip(widget.tripId);
    if (trip == null) return const Scaffold();
    final now = DateTime.now();
    final phase = trip.phase(now);
    final byBag = context.select((PreferencesCubit c) => c.state.groupByBag);
    final items = _onlyOpen
        ? trip.items.where((i) => !i.isPacked).toList()
        : trip.items;
    final issues = checkTrip(trip);
    return Scaffold(
      appBar: AppBar(
        title: Text(trip.name),
        actions: [
          IconButton(
            tooltip: _onlyOpen ? 'Show packed items' : 'Hide packed items',
            onPressed: () => setState(() => _onlyOpen = !_onlyOpen),
            icon: Icon(
              _onlyOpen
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
            ),
          ),
          PopupMenuButton<_TripAction>(
            tooltip: 'Trip options',
            onSelected: (action) => _run(action, trip),
            itemBuilder: (_) => [
              for (final (value, label) in [
                (_TripAction.edit, 'Edit trip'),
                (
                  _TripAction.group,
                  byBag ? 'Group by category' : 'Group by bag',
                ),
                (_TripAction.template, 'Save as template'),
                (_TripAction.share, 'Copy list'),
                if (phase == TripPhase.away && !trip.isReturning)
                  (_TripAction.goHome, 'Pack for home'),
                (_TripAction.delete, 'Delete trip'),
              ])
                PopupMenuItem(value: value, child: Text(label)),
            ],
          ),
        ],
      ),
      floatingActionButton: phase == TripPhase.home
          ? null
          : FloatingActionButton.extended(
              heroTag: 'addItem',
              onPressed: () => context.push<void>(ItemPage(tripId: trip.id)),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add item'),
            ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
        children: [
          TripHeader(trip: trip, issues: issues),
          const SizedBox(height: 14),
          if (phase == TripPhase.home)
            FilledButton.icon(
              onPressed: () => context.push<void>(ReviewPage(tripId: trip.id)),
              icon: const Icon(Icons.rate_review_outlined),
              label: Text(trip.isReviewed ? 'Edit review' : 'Review the trip'),
            )
          else if (trip.packedCount < trip.items.length)
            FilledButton.icon(
              onPressed: () =>
                  context.push<void>(PackModePage(tripId: trip.id)),
              icon: const Icon(Icons.play_arrow_rounded),
              label: Text(trip.isReturning ? 'Pack for home' : 'Start packing'),
            ),
          if (items.isEmpty)
            EmptyState(
              icon: Icons.task_alt_rounded,
              title: trip.items.isEmpty ? 'Empty list' : 'Everything is in',
              message: trip.items.isEmpty
                  ? 'Add the first thing you cannot leave without.'
                  : 'Zip it up and go.',
            ),
          if (byBag) ...[
            for (final bag in trip.luggage)
              _Group(
                title: bag.name,
                icon: bagIcon(bag.kind),
                color: context.colors.primary,
                trip: trip,
                items: items
                    .where((i) => i.luggageId == bag.id && !i.isWorn)
                    .toList(),
              ),
            _Group(
              title: 'Worn on the way',
              icon: Icons.directions_walk_rounded,
              color: context.colors.onSurfaceVariant,
              trip: trip,
              items: items.where((i) => i.isWorn).toList(),
            ),
          ] else
            for (final category in ItemCategory.values)
              _Group(
                title: category.label,
                icon: category.icon,
                color: category.color,
                trip: trip,
                items: items.where((i) => i.category == category).toList(),
              ),
        ],
      ),
    );
  }
}

/// Plain-text list with check marks.
String shareText(Trip trip) => [
  '${trip.name}, ${dateRange(trip)}',
  for (final category in ItemCategory.values)
    if (trip.items.any((i) => i.category == category)) ...[
      '',
      category.label,
      for (final i in trip.items.where((i) => i.category == category))
        '[${i.isPacked ? 'x' : ' '}] ${i.label}',
    ],
].join('\n');

class _Group extends StatelessWidget {
  const _Group({
    required this.title,
    required this.icon,
    required this.color,
    required this.trip,
    required this.items,
  });

  final String title;
  final IconData icon;
  final Color color;
  final Trip trip;
  final List<PackItem> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    final grams = items.fold(0, (sum, i) => sum + i.totalGrams);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(2, 22, 2, 8),
          child: Row(
            children: [
              Icon(icon, size: 20, color: color),
              const SizedBox(width: 8),
              Expanded(child: Text(title, style: context.text.titleMedium)),
              Text(
                context.unit.small(grams),
                style: context.text.labelLarge?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (final (i, item) in items.indexed) ...[
                if (i > 0) const Divider(indent: 52),
                ItemTile(trip: trip, item: item),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
