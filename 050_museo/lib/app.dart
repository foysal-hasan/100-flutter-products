import 'package:museo/core/core.dart';

import 'data/repositories.dart';
import 'data/visitor_repositories.dart';
import 'domain/building.dart';
import 'domain/museum.dart';
import 'domain/tour.dart';
import 'domain/visit.dart';
import 'presentation/cubits/audio_cubit.dart';
import 'presentation/cubits/settings_cubit.dart';
import 'presentation/cubits/tour_cubit.dart';
import 'presentation/pages/collection_page.dart';
import 'presentation/pages/map_page.dart';
import 'presentation/pages/my_museum_page.dart';
import 'presentation/pages/today_page.dart';
import 'presentation/pages/tours_page.dart';
import 'presentation/widgets/intro_art.dart';
import 'presentation/widgets/seen_listener.dart';

const _brand = Brand(
  color: Color(0xFF7C2D12),
  accent: Color(0xFFB08D57),
  font: BrandFont.playfairDisplay,
  radius: 6,
  lightBackground: Color(0xFFFAF7F2),
  darkBackground: Color(0xFF14110F),
);

class MuseoApp extends StatelessWidget {
  const MuseoApp({super.key, required this.services});

  final AppServices services;

  @override
  Widget build(BuildContext context) => BrandedApp(
    services: services,
    title: 'Museo',
    brand: _brand,
    providers: [
      BlocProvider<CollectionCubit<Exhibition>>(
        lazy: false,
        create: (_) => CollectionCubit(exhibitionRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Artist>>(
        lazy: false,
        create: (_) => CollectionCubit(artistRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Artwork>>(
        lazy: false,
        create: (_) => CollectionCubit(artworkRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Room>>(
        lazy: false,
        create: (_) => CollectionCubit(roomRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Tour>>(
        lazy: false,
        create: (_) => CollectionCubit(tourRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Album>>(
        lazy: false,
        create: (_) => CollectionCubit(albumRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<ArtNote>>(
        lazy: false,
        create: (_) => CollectionCubit(noteRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<SeenWork>>(
        lazy: false,
        create: (_) => CollectionCubit(seenRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<SlotSale>>(
        lazy: false,
        create: (_) => CollectionCubit(slotRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Ticket>>(
        lazy: false,
        create: (_) => CollectionCubit(ticketRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<MuseumEvent>>(
        lazy: false,
        create: (_) => CollectionCubit(eventRepository(services.api)),
      ),
      BlocProvider<SettingsCubit>(create: (_) => SettingsCubit(services)),
      BlocProvider<AudioCubit>(
        create: (_) => AudioCubit(speed: SettingsCubit.restore(services).speed),
      ),
      BlocProvider<TourCubit>(create: (_) => TourCubit()),
    ],
    intro: const [
      IntroSlide(
        icon: Icons.museum_rounded,
        artwork: GalleryArtwork(),
        title: 'Every picture has a voice',
        body:
            'Type the number on the wall and listen, or read along sentence '
            'by sentence.',
      ),
      IntroSlide(
        icon: Icons.route_rounded,
        artwork: RouteArtwork(),
        title: 'Never circle the same room twice',
        body:
            'Tours take the shortest way through the building, step-free if '
            'you need it.',
      ),
      IntroSlide(
        icon: Icons.confirmation_number_rounded,
        artwork: TicketArtwork(),
        title: 'Walk past the queue',
        body:
            'Book an entry time, join talks, and keep notes on the works you '
            'love.',
      ),
    ],
    requiresAccount: true,
    authArtwork: const GalleryArtwork(),
    home: const SeenListener(
      child: AppShell(
        tabs: [
          ShellTab(
            label: 'Today',
            icon: Icons.museum_outlined,
            selectedIcon: Icons.museum_rounded,
            page: TodayPage(),
          ),
          ShellTab(
            label: 'Collection',
            icon: Icons.grid_view_outlined,
            selectedIcon: Icons.grid_view_rounded,
            page: CollectionPage(),
          ),
          ShellTab(
            label: 'Map',
            icon: Icons.map_outlined,
            selectedIcon: Icons.map_rounded,
            page: MapPage(),
          ),
          ShellTab(
            label: 'Tours',
            icon: Icons.route_rounded,
            page: ToursPage(),
          ),
          ShellTab(
            label: 'Mine',
            icon: Icons.bookmark_border_rounded,
            selectedIcon: Icons.bookmark_rounded,
            page: MyMuseumPage(),
          ),
        ],
      ),
    ),
  );
}
