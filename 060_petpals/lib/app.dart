import 'package:petpals/core/core.dart';

import 'data/mappers.dart';
import 'data/people_mappers.dart';
import 'domain/application.dart';
import 'domain/care.dart';
import 'domain/home_match.dart';
import 'domain/people.dart';
import 'domain/pet.dart';
import 'presentation/cubits/settings_cubit.dart';
import 'presentation/pages/adopt_page.dart';
import 'presentation/pages/applications_page.dart';
import 'presentation/pages/inbox_page.dart';
import 'presentation/pages/my_pets_page.dart';
import 'presentation/pages/nearby_page.dart';
import 'presentation/pet_scope.dart';
import 'presentation/widgets/intro_artwork.dart';

class PetPalsApp extends StatelessWidget {
  const PetPalsApp({super.key, required this.services});

  final AppServices services;

  /// Provides one REST collection to the whole app.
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
    title: 'PetPals',
    brand: const Brand(
      color: Color(0xFFC2500A),
      accent: Color(0xFF0F766E),
      font: BrandFont.outfit,
      radius: 28,
      lightBackground: Color(0xFFFFFAF0),
    ),
    providers: [
      _collection<Pet>('/pets', petFromJson, petToJson),
      _collection<Shelter>('/shelters', shelterFromJson, shelterToJson),
      _collection<HomeProfile>('/home', homeFromJson, homeToJson),
      _collection<AdoptionApplication>(
        '/applications',
        applicationFromJson,
        applicationToJson,
      ),
      _collection<CareTask>('/tasks', taskFromJson, taskToJson),
      _collection<CareRecord>('/records', recordFromJson, recordToJson),
      _collection<WeighIn>('/weights', weightFromJson, weightToJson),
      _collection<PetAlert>('/alerts', alertFromJson, alertToJson),
      _collection<Sighting>('/sightings', sightingFromJson, sightingToJson),
      _collection<Member>('/members', memberFromJson, memberToJson),
      _collection<Bond>('/bonds', bondFromJson, bondToJson),
      _collection<Report>('/reports', reportFromJson, reportToJson),
      BlocProvider<SettingsCubit>(create: (_) => SettingsCubit(services)),
    ],
    intro: const [
      IntroSlide(
        icon: Icons.pets_rounded,
        title: 'Someone is waiting for you',
        body: 'Describe your home once and see which shelter pets fit it.',
        artwork: PetsArtwork(),
      ),
      IntroSlide(
        icon: Icons.event_repeat_rounded,
        title: 'Care without guesswork',
        body: 'Vaccines, tablets, weight and costs in one calm plan.',
        artwork: CareArtwork(),
      ),
    ],
    requiresAccount: true,
    authArtwork: const PetsArtwork(isRow: true),
    home: AppShell(
      tabs: [
        const ShellTab(
          label: 'Adopt',
          icon: Icons.pets_outlined,
          selectedIcon: Icons.pets_rounded,
          page: AdoptPage(),
        ),
        const ShellTab(
          label: 'Applied',
          icon: Icons.assignment_outlined,
          selectedIcon: Icons.assignment_rounded,
          page: ApplicationsPage(),
        ),
        const ShellTab(
          label: 'My pets',
          icon: Icons.home_outlined,
          selectedIcon: Icons.home_rounded,
          page: MyPetsPage(),
        ),
        const ShellTab(
          label: 'Nearby',
          icon: Icons.campaign_outlined,
          selectedIcon: Icons.campaign_rounded,
          page: NearbyPage(),
        ),
        ShellTab(
          label: 'Inbox',
          icon: Icons.notifications_none_rounded,
          selectedIcon: Icons.notifications_rounded,
          badge: (context) => context.watchUnread(),
          page: const InboxPage(),
        ),
      ],
    ),
  );
}
