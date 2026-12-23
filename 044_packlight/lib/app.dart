import 'package:packlight/core/core.dart';

import 'data/mappers.dart';
import 'domain/gear.dart';
import 'domain/trip.dart';
import 'presentation/cubits/preferences_cubit.dart';
import 'presentation/pages/closet_page.dart';
import 'presentation/pages/insights_page.dart';
import 'presentation/pages/templates_page.dart';
import 'presentation/pages/trips_page.dart';
import 'presentation/widgets/intro_art.dart';

class PacklightApp extends StatelessWidget {
  const PacklightApp({super.key, required this.services});

  final AppServices services;

  @override
  Widget build(BuildContext context) => BrandedApp(
    services: services,
    title: 'PackLight',
    brand: const Brand(
      color: Color(0xFF4D7C0F),
      accent: Color(0xFFEAB308),
      font: BrandFont.dmSans,
      radius: 10,
      lightBackground: Color(0xFFF7F7EE),
    ),
    intro: const [
      IntroSlide(
        icon: Icons.luggage_rounded,
        title: 'See through your suitcase',
        body:
            'Every gram stacks up in the x-ray, so you know it is too heavy '
            'before the airline does.',
        artwork: XrayArtwork(),
      ),
      IntroSlide(
        icon: Icons.checklist_rounded,
        title: 'Lists that learn',
        body:
            'Nights and weather write the list. Things you never use quietly '
            'drop off the next one.',
        artwork: ListArtwork(),
      ),
    ],
    providers: [
      BlocProvider<PreferencesCubit>(create: (_) => PreferencesCubit(services)),
      BlocProvider<CollectionCubit<Trip>>(
        lazy: false,
        create: (_) => CollectionCubit<Trip>(tripRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Gear>>(
        lazy: false,
        create: (_) => CollectionCubit<Gear>(gearRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<PackTemplate>>(
        lazy: false,
        create: (_) =>
            CollectionCubit<PackTemplate>(templateRepository(services.api)),
      ),
    ],
    home: const AppShell(
      tabs: [
        ShellTab(
          label: 'Trips',
          icon: Icons.luggage_outlined,
          selectedIcon: Icons.luggage,
          page: TripsPage(),
        ),
        ShellTab(
          label: 'Closet',
          icon: Icons.checkroom_outlined,
          selectedIcon: Icons.checkroom,
          page: ClosetPage(),
        ),
        ShellTab(
          label: 'Templates',
          icon: Icons.dashboard_customize_outlined,
          selectedIcon: Icons.dashboard_customize,
          page: TemplatesPage(),
        ),
        ShellTab(
          label: 'Insights',
          icon: Icons.insights_outlined,
          selectedIcon: Icons.insights,
          page: InsightsPage(),
        ),
      ],
    ),
  );
}
