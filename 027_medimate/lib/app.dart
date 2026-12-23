import 'package:medimate/core/core.dart';

import 'data/mappers.dart';
import 'domain/care.dart';
import 'domain/dose.dart';
import 'domain/medication.dart';
import 'presentation/cubits/prefs_cubit.dart';
import 'presentation/pages/cabinet_page.dart';
import 'presentation/pages/health_page.dart';
import 'presentation/pages/history_page.dart';
import 'presentation/pages/today_page.dart';
import 'presentation/widgets/intro_art.dart';

class MediMateApp extends StatelessWidget {
  const MediMateApp({super.key, required this.services});

  final AppServices services;

  static const _brand = Brand(
    color: Color(0xFF0891B2),
    accent: Color(0xFFF59E0B),
    radius: 14,
    lightBackground: Color(0xFFF3F9FB),
  );

  @override
  Widget build(BuildContext context) => BrandedApp(
    services: services,
    title: 'MediMate',
    brand: _brand,
    requiresAccount: true,
    authArtwork: const AuthArt(),
    intro: const [
      IntroSlide(
        icon: Icons.medication_rounded,
        artwork: IntroDosesArt(),
        title: 'Know what is next',
        body: 'Every dose of the day in order, with one tap to record it.',
      ),
      IntroSlide(
        icon: Icons.inventory_2_rounded,
        title: 'Never run out',
        body: 'Stock follows each dose and shows the day it will be empty.',
      ),
      IntroSlide(
        icon: Icons.family_restroom_rounded,
        title: 'Look after everyone',
        body: 'Separate schedules for you, your parents and your children.',
      ),
    ],
    providers: [
      BlocProvider<PrefsCubit>(create: (_) => PrefsCubit(services)),
      BlocProvider<CollectionCubit<Medication>>(
        lazy: false,
        create: (_) => CollectionCubit<Medication>(
          RestRepository<Medication>(
            api: services.api,
            path: '/medications',
            fromJson: medicationFromJson,
            toJson: medicationToJson,
          ),
        ),
      ),
      BlocProvider<CollectionCubit<DoseLog>>(
        lazy: false,
        create: (_) => CollectionCubit<DoseLog>(
          RestRepository<DoseLog>(
            api: services.api,
            path: '/doses',
            fromJson: doseFromJson,
            toJson: doseToJson,
          ),
        ),
      ),
      BlocProvider<CollectionCubit<Refill>>(
        lazy: false,
        create: (_) => CollectionCubit<Refill>(
          RestRepository<Refill>(
            api: services.api,
            path: '/refills',
            fromJson: refillFromJson,
            toJson: refillToJson,
          ),
        ),
      ),
      BlocProvider<CollectionCubit<Person>>(
        lazy: false,
        create: (_) => CollectionCubit<Person>(
          RestRepository<Person>(
            api: services.api,
            path: '/people',
            fromJson: personFromJson,
            toJson: personToJson,
          ),
        ),
      ),
      BlocProvider<CollectionCubit<CareContact>>(
        lazy: false,
        create: (_) => CollectionCubit<CareContact>(
          RestRepository<CareContact>(
            api: services.api,
            path: '/contacts',
            fromJson: contactFromJson,
            toJson: contactToJson,
          ),
        ),
      ),
      BlocProvider<CollectionCubit<Visit>>(
        lazy: false,
        create: (_) => CollectionCubit<Visit>(
          RestRepository<Visit>(
            api: services.api,
            path: '/visits',
            fromJson: visitFromJson,
            toJson: visitToJson,
          ),
        ),
      ),
      BlocProvider<CollectionCubit<Measurement>>(
        lazy: false,
        create: (_) => CollectionCubit<Measurement>(
          RestRepository<Measurement>(
            api: services.api,
            path: '/measurements',
            fromJson: measurementFromJson,
            toJson: measurementToJson,
          ),
        ),
      ),
    ],
    home: const AppShell(
      tabs: [
        ShellTab(
          label: 'Today',
          icon: Icons.schedule_rounded,
          page: TodayPage(),
        ),
        ShellTab(
          label: 'Cabinet',
          icon: Icons.medication_outlined,
          selectedIcon: Icons.medication,
          page: CabinetPage(),
        ),
        ShellTab(
          label: 'History',
          icon: Icons.calendar_month_outlined,
          selectedIcon: Icons.calendar_month,
          page: HistoryPage(),
        ),
        ShellTab(
          label: 'Health',
          icon: Icons.monitor_heart_outlined,
          selectedIcon: Icons.monitor_heart,
          page: HealthPage(),
        ),
      ],
    ),
  );
}
