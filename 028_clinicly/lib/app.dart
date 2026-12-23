import 'package:clinicly/core/core.dart';

import 'data/mappers.dart';
import 'domain/appointment.dart';
import 'domain/billing.dart';
import 'domain/doctor.dart';
import 'domain/patient.dart';
import 'domain/record.dart';
import 'domain/slot_finder.dart';
import 'presentation/cubits/prefs_cubit.dart';
import 'presentation/pages/find_page.dart';
import 'presentation/pages/home_page.dart';
import 'presentation/pages/messages_page.dart';
import 'presentation/pages/records_page.dart';
import 'presentation/pages/visits_page.dart';
import 'presentation/widgets/intro_art.dart';

class CliniclyApp extends StatelessWidget {
  const CliniclyApp({super.key, required this.services});

  final AppServices services;

  static const _brand = Brand(
    color: Color(0xFF0D9488),
    accent: Color(0xFFF97066),
    font: BrandFont.plusJakartaSans,
    radius: 20,
  );

  @override
  Widget build(BuildContext context) => BrandedApp(
    services: services,
    title: 'Clinicly',
    brand: _brand,
    requiresAccount: true,
    authArtwork: const DoctorsArt(columns: 4, rows: 1),
    intro: const [
      IntroSlide(
        icon: Icons.medical_services_rounded,
        artwork: DoctorsArt(),
        title: 'Doctors with time for you',
        body: 'Compare reviews, prices and the next free appointment.',
      ),
      IntroSlide(
        icon: Icons.event_available_rounded,
        title: 'Book in a minute',
        body:
            'See what insurance pays before you confirm. Move or cancel here.',
      ),
      IntroSlide(
        icon: Icons.folder_shared_rounded,
        title: 'Everything after the visit',
        body: 'Summaries, results, bills and answers, for the whole family.',
      ),
    ],
    providers: [
      BlocProvider<PrefsCubit>(create: (_) => PrefsCubit(services)),
      BlocProvider<CollectionCubit<Doctor>>(
        lazy: false,
        create: (_) => CollectionCubit<Doctor>(
          RestRepository<Doctor>(
            api: services.api,
            path: '/doctors',
            fromJson: doctorFromJson,
            toJson: doctorToJson,
          ),
        ),
      ),
      BlocProvider<CollectionCubit<Clinic>>(
        lazy: false,
        create: (_) => CollectionCubit<Clinic>(
          RestRepository<Clinic>(
            api: services.api,
            path: '/clinics',
            fromJson: clinicFromJson,
            toJson: clinicToJson,
          ),
        ),
      ),
      BlocProvider<CollectionCubit<BusyBlock>>(
        lazy: false,
        create: (_) => CollectionCubit<BusyBlock>(
          RestRepository<BusyBlock>(
            api: services.api,
            path: '/busy',
            fromJson: busyFromJson,
            toJson: busyToJson,
          ),
        ),
      ),
      BlocProvider<CollectionCubit<Review>>(
        lazy: false,
        create: (_) => CollectionCubit<Review>(
          RestRepository<Review>(
            api: services.api,
            path: '/reviews',
            fromJson: reviewFromJson,
            toJson: reviewToJson,
          ),
        ),
      ),
      BlocProvider<CollectionCubit<Patient>>(
        lazy: false,
        create: (_) => CollectionCubit<Patient>(
          RestRepository<Patient>(
            api: services.api,
            path: '/patients',
            fromJson: patientFromJson,
            toJson: patientToJson,
          ),
        ),
      ),
      BlocProvider<CollectionCubit<Appointment>>(
        lazy: false,
        create: (_) => CollectionCubit<Appointment>(
          RestRepository<Appointment>(
            api: services.api,
            path: '/appointments',
            fromJson: appointmentFromJson,
            toJson: appointmentToJson,
          ),
        ),
      ),
      BlocProvider<CollectionCubit<Bill>>(
        lazy: false,
        create: (_) => CollectionCubit<Bill>(
          RestRepository<Bill>(
            api: services.api,
            path: '/bills',
            fromJson: billFromJson,
            toJson: billToJson,
          ),
        ),
      ),
      BlocProvider<CollectionCubit<MedicalRecord>>(
        lazy: false,
        create: (_) => CollectionCubit<MedicalRecord>(
          RestRepository<MedicalRecord>(
            api: services.api,
            path: '/records',
            fromJson: recordFromJson,
            toJson: recordToJson,
          ),
        ),
      ),
      BlocProvider<CollectionCubit<CareMessage>>(
        lazy: false,
        create: (_) => CollectionCubit<CareMessage>(
          RestRepository<CareMessage>(
            api: services.api,
            path: '/messages',
            fromJson: messageFromJson,
            toJson: messageToJson,
          ),
        ),
      ),
    ],
    home: AppShell(
      tabs: [
        const ShellTab(
          label: 'Home',
          icon: Icons.home_outlined,
          selectedIcon: Icons.home_rounded,
          page: HomePage(),
        ),
        const ShellTab(
          label: 'Find',
          icon: Icons.search_rounded,
          page: FindPage(),
        ),
        const ShellTab(
          label: 'Visits',
          icon: Icons.calendar_month_outlined,
          selectedIcon: Icons.calendar_month,
          page: VisitsPage(),
        ),
        const ShellTab(
          label: 'Records',
          icon: Icons.folder_outlined,
          selectedIcon: Icons.folder,
          page: RecordsPage(),
        ),
        ShellTab(
          label: 'Messages',
          icon: Icons.chat_bubble_outline_rounded,
          selectedIcon: Icons.chat_bubble_rounded,
          page: const MessagesPage(),
          badge: (context) => context
              .watch<CollectionCubit<CareMessage>>()
              .items
              .where((m) => !m.isRead)
              .length,
        ),
      ],
    ),
  );
}
