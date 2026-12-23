import 'package:fuelmate/core/core.dart';

import 'data/repositories.dart';
import 'domain/costs.dart';
import 'domain/fuel.dart';
import 'domain/service.dart';
import 'domain/trip.dart';
import 'domain/vehicle.dart';
import 'presentation/cubits/prefs_cubit.dart';
import 'presentation/pages/dashboard_page.dart';
import 'presentation/pages/garage_page.dart';
import 'presentation/pages/log_page.dart';
import 'presentation/pages/services_page.dart';
import 'presentation/pages/stats_page.dart';
import 'presentation/widgets/intro_art.dart';

class FuelMateApp extends StatelessWidget {
  const FuelMateApp({super.key, required this.services});

  final AppServices services;

  @override
  Widget build(BuildContext context) => BrandedApp(
    services: services,
    title: 'FuelMate',
    brand: const Brand(
      color: Color(0xFFDC2626),
      accent: Color(0xFFF59E0B),
      font: BrandFont.manrope,
      radius: 12,
    ),
    providers: [
      BlocProvider<PrefsCubit>(create: (_) => PrefsCubit(services)),
      BlocProvider<CollectionCubit<Vehicle>>(
        lazy: false,
        create: (_) => CollectionCubit(Repositories.vehicles(services.api)),
      ),
      BlocProvider<CollectionCubit<FillUp>>(
        lazy: false,
        create: (_) => CollectionCubit(Repositories.fillUps(services.api)),
      ),
      BlocProvider<CollectionCubit<Expense>>(
        lazy: false,
        create: (_) => CollectionCubit(Repositories.expenses(services.api)),
      ),
      BlocProvider<CollectionCubit<ServiceTask>>(
        lazy: false,
        create: (_) => CollectionCubit(Repositories.tasks(services.api)),
      ),
      BlocProvider<CollectionCubit<ServiceRecord>>(
        lazy: false,
        create: (_) => CollectionCubit(Repositories.records(services.api)),
      ),
      BlocProvider<CollectionCubit<Trip>>(
        lazy: false,
        create: (_) => CollectionCubit(Repositories.trips(services.api)),
      ),
      BlocProvider<CollectionCubit<VehicleDocument>>(
        lazy: false,
        create: (_) => CollectionCubit(Repositories.documents(services.api)),
      ),
    ],
    intro: const [
      IntroSlide(
        icon: Icons.speed_rounded,
        title: 'Know what your car drinks',
        body:
            'Log each fill-up in seconds. FuelMate works out real consumption '
            'and how far you can still go.',
        artwork: ClusterArt(),
      ),
      IntroSlide(
        icon: Icons.build_circle_outlined,
        title: 'Never miss a service',
        body:
            'Reminders by distance, by time, or whichever comes first. Papers '
            'that expire are watched too.',
      ),
      IntroSlide(
        icon: Icons.route_rounded,
        title: 'Every cost, every trip',
        body:
            'See the true price per kilometre and claim business trips with a '
            'ready-made logbook.',
      ),
    ],
    requiresAccount: true,
    authArtwork: const CarArt(),
    home: const AppShell(
      tabs: [
        ShellTab(
          label: 'Dash',
          icon: Icons.speed_rounded,
          page: DashboardPage(),
        ),
        ShellTab(
          label: 'Log',
          icon: Icons.receipt_long_outlined,
          selectedIcon: Icons.receipt_long_rounded,
          page: LogPage(),
        ),
        ShellTab(
          label: 'Service',
          icon: Icons.build_outlined,
          selectedIcon: Icons.build_rounded,
          page: ServicesPage(),
        ),
        ShellTab(
          label: 'Stats',
          icon: Icons.insights_rounded,
          page: StatsPage(),
        ),
        ShellTab(
          label: 'Garage',
          icon: Icons.garage_outlined,
          selectedIcon: Icons.garage_rounded,
          page: GaragePage(),
        ),
      ],
    ),
  );
}
