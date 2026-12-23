import 'package:tablevine/core/core.dart';

import 'data/mappers.dart';
import 'domain/booking.dart';
import 'domain/dining_event.dart';
import 'domain/guest.dart';
import 'domain/table_alert.dart';
import 'domain/venue.dart';
import 'domain/visit.dart';
import 'presentation/cubits/preferences_cubit.dart';
import 'presentation/cubits/search_cubit.dart';
import 'presentation/pages/bookings_page.dart';
import 'presentation/pages/events_page.dart';
import 'presentation/pages/explore_page.dart';
import 'presentation/pages/profile_page.dart';
import 'presentation/pages/saved_page.dart';
import 'presentation/widgets/intro_art.dart';

class TableVineApp extends StatelessWidget {
  const TableVineApp({super.key, required this.services});

  final AppServices services;

  @override
  Widget build(BuildContext context) => BrandedApp(
    services: services,
    title: 'TableVine',
    brand: const Brand(
      color: Color(0xFF7A1F3D),
      accent: Color(0xFFB8925A),
      font: BrandFont.playfairDisplay,
      bodyFont: BrandFont.dmSans,
      radius: 6,
      lightBackground: Color(0xFFFAF7F2),
    ),
    providers: [
      BlocProvider<CollectionCubit<Venue>>(
        lazy: false,
        create: (_) => CollectionCubit(venueRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Booking>>(
        lazy: false,
        create: (_) => CollectionCubit(bookingRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<DiningEvent>>(
        lazy: false,
        create: (_) => CollectionCubit(eventRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Guest>>(
        lazy: false,
        create: (_) => CollectionCubit(guestRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<TableAlert>>(
        lazy: false,
        create: (_) => CollectionCubit(alertRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Visit>>(
        lazy: false,
        create: (_) => CollectionCubit(visitRepository(services.api)),
      ),
      BlocProvider<PreferencesCubit>(create: (_) => PreferencesCubit(services)),
      BlocProvider<SearchCubit>(
        create: (context) {
          final preferences = context.read<PreferencesCubit>().state;
          return SearchCubit(
            party: preferences.party,
            hour: preferences.arrivalHour,
          );
        },
      ),
    ],
    intro: const [
      IntroSlide(
        icon: Icons.table_restaurant_rounded,
        title: 'Tables, not phone calls',
        body:
            'See what is really free tonight, choose where to sit, and be done '
            'in a minute.',
        artwork: IntroStreet(),
      ),
      IntroSlide(
        icon: Icons.notifications_active_rounded,
        title: 'Fully booked is not the end',
        body: 'We watch the evening you want and tell you when a table opens.',
        artwork: IntroAlert(),
      ),
    ],
    requiresAccount: true,
    authArtwork: const AuthBanner(),
    home: const AppShell(
      tabs: [
        ShellTab(
          label: 'Explore',
          icon: Icons.wine_bar_outlined,
          selectedIcon: Icons.wine_bar_rounded,
          page: ExplorePage(),
        ),
        ShellTab(
          label: 'Evenings',
          icon: Icons.local_activity_outlined,
          selectedIcon: Icons.local_activity_rounded,
          page: EventsPage(),
        ),
        ShellTab(
          label: 'Bookings',
          icon: Icons.event_seat_outlined,
          selectedIcon: Icons.event_seat_rounded,
          page: BookingsPage(),
        ),
        ShellTab(
          label: 'Wish list',
          icon: Icons.bookmark_border_rounded,
          selectedIcon: Icons.bookmark_rounded,
          page: SavedPage(),
        ),
        ShellTab(
          label: 'Profile',
          icon: Icons.person_outline_rounded,
          selectedIcon: Icons.person_rounded,
          page: ProfilePage(),
        ),
      ],
    ),
  );
}
