import 'package:fleetview/core/core.dart';

import 'data/mappers.dart';
import 'domain/audit.dart';
import 'domain/driver.dart';
import 'domain/fuel.dart';
import 'domain/trip.dart';
import 'domain/vehicle.dart';
import 'domain/workshop.dart';
import 'presentation/cubits/prefs_cubit.dart';
import 'presentation/pages/fleet_page.dart';
import 'presentation/pages/map_page.dart';
import 'presentation/pages/reports_page.dart';
import 'presentation/pages/trips_page.dart';
import 'presentation/pages/workshop_page.dart';
import 'presentation/widgets/intro_art.dart';

class FleetViewApp extends StatelessWidget {
  const FleetViewApp({super.key, required this.services});

  final AppServices services;

  BlocProvider<CollectionCubit<T>> _collection<T extends Entity>(
    String path,
    T Function(Json json) fromJson,
    Json Function(T item) toJson,
  ) => BlocProvider<CollectionCubit<T>>(
    lazy: false,
    create: (_) => CollectionCubit<T>(
      RestRepository<T>(
        api: services.api,
        path: path,
        fromJson: fromJson,
        toJson: toJson,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => BrandedApp(
    services: services,
    title: 'FleetView',
    brand: const Brand(
      color: Color(0xFFEA580C),
      font: BrandFont.spaceGrotesk,
      radius: 8,
      defaultMode: ThemeMode.dark,
    ),
    providers: [
      _collection<Vehicle>('/vehicles', vehicleFromJson, vehicleToJson),
      _collection<Driver>('/drivers', driverFromJson, driverToJson),
      _collection<Trip>('/trips', tripFromJson, tripToJson),
      _collection<WorkOrder>('/orders', orderFromJson, orderToJson),
      _collection<Inspection>(
        '/inspections',
        inspectionFromJson,
        inspectionToJson,
      ),
      _collection<FuelLog>('/fuel', fuelFromJson, fuelToJson),
      _collection<SafetyEvent>('/safety', safetyFromJson, safetyToJson),
      _collection<AuditEntry>('/audit', auditFromJson, auditToJson),
      BlocProvider<PrefsCubit>(create: (_) => PrefsCubit(services)),
    ],
    intro: const [
      IntroSlide(
        icon: Icons.map_rounded,
        artwork: RouteArt(),
        title: 'Every truck, one glance',
        body:
            'Follow trips across the district and see who is late before the '
            'customer calls.',
      ),
      IntroSlide(
        icon: Icons.checklist_rounded,
        artwork: CheckArt(),
        title: 'Faults never get lost',
        body:
            'A failed check opens a work order and keeps an unsafe vehicle off '
            'the road.',
      ),
    ],
    requiresAccount: true,
    authArtwork: const RouteArt(),
    home: AppShell(
      tabs: [
        const ShellTab(
          label: 'Map',
          icon: Icons.map_outlined,
          selectedIcon: Icons.map_rounded,
          page: MapPage(),
        ),
        ShellTab(
          label: 'Trips',
          icon: Icons.route_outlined,
          selectedIcon: Icons.route_rounded,
          page: const TripsPage(),
          badge: (context) => context
              .watch<CollectionCubit<Trip>>()
              .items
              .where((t) => t.isLate(DateTime.now()))
              .length,
        ),
        const ShellTab(
          label: 'Fleet',
          icon: Icons.local_shipping_outlined,
          selectedIcon: Icons.local_shipping_rounded,
          page: FleetPage(),
        ),
        const ShellTab(
          label: 'Workshop',
          icon: Icons.build_outlined,
          selectedIcon: Icons.build_rounded,
          page: WorkshopPage(),
        ),
        const ShellTab(
          label: 'Reports',
          icon: Icons.insights_rounded,
          page: ReportsPage(),
        ),
      ],
    ),
  );
}
