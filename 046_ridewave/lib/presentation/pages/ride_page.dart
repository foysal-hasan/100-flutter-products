import 'package:ridewave/core/core.dart';

import '../actions/ride_actions.dart';
import '../cubits/trip_cubit.dart';
import '../widgets/active_panel.dart';
import '../widgets/city_map.dart';
import '../widgets/home_panel.dart';
import '../widgets/quote_panel.dart';
import 'inbox_page.dart';

class RidePage extends StatelessWidget {
  const RidePage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: BlocConsumer<TripCubit, TripState>(
      listenWhen: (a, b) =>
          a.phase != b.phase && b.phase == TripPhase.completed,
      listener: (context, trip) {
        Navigator.of(context).popUntil((route) => route.isFirst);
        context.completeTrip(trip);
      },
      builder: (context, trip) {
        final idle = trip.phase == TripPhase.idle;
        final planning = idle && trip.destination != null;
        return LayoutBuilder(
          builder: (context, box) {
            final mapHeight = box.maxHeight * (idle && !planning ? 0.42 : 0.38);
            return Stack(
              children: [
                Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  height: mapHeight + 24,
                  child: CityMap(
                    route: trip.route,
                    car: switch (trip.phase) {
                      TripPhase.arriving || TripPhase.riding => trip.progress,
                      _ => null,
                    },
                    approaching: trip.phase == TripPhase.arriving,
                    pulse: trip.phase == TripPhase.searching
                        ? trip.progress
                        : null,
                  ),
                ),
                Positioned.fill(
                  top: mapHeight,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: context.colors.surface,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(26),
                      ),
                      boxShadow: const [
                        BoxShadow(color: Color(0x1F000000), blurRadius: 20),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(26),
                      ),
                      child: Material(
                        type: MaterialType.transparency,
                        child: trip.destination == null
                            ? const HomePanel()
                            : idle
                            ? QuotePanel(trip: trip)
                            : ActivePanel(trip: trip),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          if (planning)
                            _MapButton(
                              tooltip: 'Discard route',
                              icon: Icons.arrow_back_rounded,
                              onTap: context.read<TripCubit>().reset,
                            )
                          else
                            const _Wordmark(),
                          Badge.count(
                            count: unreadCount(context),
                            isLabelVisible: unreadCount(context) > 0,
                            child: _MapButton(
                              tooltip: 'Inbox',
                              icon: Icons.notifications_none_rounded,
                              onTap: () =>
                                  context.push<void>(const InboxPage()),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    ),
  );
}

class _MapButton extends StatelessWidget {
  const _MapButton({
    required this.tooltip,
    required this.icon,
    required this.onTap,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: tooltip,
    style: IconButton.styleFrom(
      backgroundColor: context.colors.surfaceContainerLowest,
      foregroundColor: context.colors.onSurface,
      side: BorderSide(color: context.colors.outlineVariant),
    ),
    onPressed: onTap,
    icon: Icon(icon),
  );
}

class _Wordmark extends StatelessWidget {
  const _Wordmark();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
    decoration: BoxDecoration(
      color: const Color(0xFF111827),
      borderRadius: BorderRadius.circular(99),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 6,
      children: [
        const Icon(Icons.waves_rounded, size: 18, color: Color(0xFF4ADE80)),
        Text(
          'RideWave',
          style: context.text.titleSmall?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );
}
