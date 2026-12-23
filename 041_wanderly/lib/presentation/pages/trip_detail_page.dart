import 'package:flutter/services.dart';
import 'package:wanderly/core/core.dart';

import '../../domain/planner.dart';
import '../../domain/trip.dart';
import '../cubits/preferences_cubit.dart';
import '../travel_context.dart';
import '../widgets/agenda_tiles.dart';
import '../widgets/day_strip.dart';
import '../widgets/scene.dart';
import '../widgets/trip_cards.dart';
import '../widgets/trip_shortcuts.dart';
import 'activity_sheet.dart';
import 'trip_form_page.dart';

enum _TripAction { edit, duplicate, share, delete }

class TripDetailPage extends StatefulWidget {
  const TripDetailPage({super.key, required this.tripId});

  final String tripId;

  @override
  State<TripDetailPage> createState() => _TripDetailPageState();
}

class _TripDetailPageState extends State<TripDetailPage> {
  late int _day =
      context.read<TripCubit>().byId(widget.tripId)?.dayOf(DateTime.now()) ?? 0;

  Future<void> _run(_TripAction action, Trip trip) async {
    switch (action) {
      case _TripAction.edit:
        await context.push<void>(TripFormPage(trip: trip));
      case _TripAction.duplicate:
        final copy = trip.duplicate(
          id: newId(),
          start: DateTime.now().dateOnly.add(const Duration(days: 30)),
        );
        final saved = await context.read<TripCubit>().add(copy);
        if (saved && mounted) {
          context.toast('Copied. The new plan starts in 30 days.');
        }
      case _TripAction.share:
        final text = shareText(trip, context.read<BookingCubit>().items);
        await Clipboard.setData(ClipboardData(text: text));
        if (mounted) context.toast('Itinerary copied, ready to paste');
      case _TripAction.delete:
        final confirmed = await context.confirm(
          title: 'Delete ${trip.title}?',
          message: 'Its bookings and expenses are deleted too.',
          action: 'Delete',
        );
        if (!confirmed || !mounted) return;
        final removal = context.removeTrip(trip);
        context.pop<void>();
        await removal;
    }
  }

  Future<void> _add(Trip trip) async {
    final start = nextFreeSlot(
      trip,
      context.read<BookingCubit>().items,
      _day,
      dayStart: context.read<PreferencesCubit>().state.dayStart * 60,
    );
    final activity = await context.sheet<Activity>(
      (_) => ActivitySheet(trip: trip, day: _day, suggestedStart: start),
    );
    if (activity == null || !mounted) return;
    setState(() => _day = activity.day);
    await context.updateTrip(trip.id, (t) => t.withActivity(activity));
  }

  @override
  Widget build(BuildContext context) {
    final trip = context.watchTrip(widget.tripId);
    if (trip == null) return const Scaffold();
    final day = _day.clamp(0, trip.days - 1);
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'addActivity',
        onPressed: () => _add(trip),
        icon: const Icon(Icons.add),
        label: const Text('Add activity'),
      ),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 230,
            foregroundColor: Colors.white,
            backgroundColor: HSLColor.fromColor(
              Color(trip.color),
            ).withLightness(0.24).toColor(),
            actions: [
              PopupMenuButton<_TripAction>(
                tooltip: 'Trip options',
                onSelected: (action) => _run(action, trip),
                itemBuilder: (_) => const [
                  PopupMenuItem(
                    value: _TripAction.edit,
                    child: Text('Edit trip'),
                  ),
                  PopupMenuItem(
                    value: _TripAction.duplicate,
                    child: Text('Duplicate'),
                  ),
                  PopupMenuItem(
                    value: _TripAction.share,
                    child: Text('Copy itinerary'),
                  ),
                  PopupMenuItem(
                    value: _TripAction.delete,
                    child: Text('Delete trip'),
                  ),
                ],
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(background: _Header(trip)),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TripShortcuts(trip),
                  const SizedBox(height: 24),
                  DayStrip(
                    trip: trip,
                    selected: day,
                    onSelected: (d) => setState(() => _day = d),
                  ),
                  DayAgenda(trip: trip, day: day),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header(this.trip);

  final Trip trip;

  @override
  Widget build(BuildContext context) => Scene(
    color: Color(trip.color),
    style: trip.style,
    seed: trip.title.length,
    child: SceneShade(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  trip.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.headlineMedium?.copyWith(
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${Fmt.dayMonth(trip.start)} to ${Fmt.date(trip.end)}',
                  style: context.text.bodyMedium?.copyWith(color: Colors.white),
                ),
              ],
            ),
          ),
          TravellerStack(trip, size: 34),
        ],
      ),
    ),
  );
}
