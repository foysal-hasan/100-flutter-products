import 'package:amora/core/core.dart';

import 'data/mappers.dart';
import 'data/safety_mapper.dart';
import 'domain/deck.dart';
import 'domain/own_profile.dart';
import 'presentation/cubits/amora_settings_cubit.dart';
import 'presentation/cubits/dates_cubit.dart';
import 'presentation/cubits/people_cubit.dart';
import 'presentation/pages/age_gate.dart';
import 'presentation/pages/dates_page.dart';
import 'presentation/pages/discover_page.dart';
import 'presentation/pages/likes_page.dart';
import 'presentation/pages/matches_page.dart';
import 'presentation/pages/you_page.dart';
import 'presentation/safety/safety_cubit.dart';
import 'presentation/widgets/couple_artwork.dart';

class AmoraApp extends StatelessWidget {
  const AmoraApp({super.key, required this.services});

  final AppServices services;

  RestRepository<T> _repository<T extends Entity>(
    String path,
    T Function(Json json) fromJson,
    Json Function(T item) toJson,
  ) => RestRepository<T>(
    api: services.api,
    path: path,
    fromJson: fromJson,
    toJson: toJson,
  );

  @override
  Widget build(BuildContext context) => BrandedApp(
    services: services,
    title: 'Amora',
    brand: const Brand(
      color: Color(0xFFE11D48),
      accent: Color(0xFF7C3AED),
      font: BrandFont.plusJakartaSans,
      radius: 28,
      lightBackground: Color(0xFFFFF6F5),
    ),
    providers: [
      BlocProvider<AmoraSettingsCubit>(
        create: (_) => AmoraSettingsCubit(services),
      ),
      BlocProvider<SafetyCubit>(
        create: (_) =>
            SafetyCubit(_repository('/safety', safetyFromJson, safetyToJson)),
      ),
      BlocProvider<CollectionCubit<OwnProfile>>(
        lazy: false,
        create: (_) => CollectionCubit<OwnProfile>(
          _repository('/self', ownFromJson, ownToJson),
        ),
      ),
      BlocProvider<PeopleCubit>(
        create: (_) => PeopleCubit(
          _repository('/profiles', profileFromJson, profileToJson),
        ),
      ),
      BlocProvider<DatesCubit>(
        create: (context) => DatesCubit(
          _repository('/dates', dateFromJson, dateToJson),
          context.read<PeopleCubit>(),
        ),
      ),
    ],
    intro: const [
      IntroSlide(
        icon: Icons.favorite_rounded,
        title: 'Fewer people, better reasons',
        body:
            'Every profile answers real questions, and we show you why you '
            'might click.',
        artwork: CoupleArtwork(),
      ),
      IntroSlide(
        icon: Icons.event_rounded,
        title: 'From hello to an actual date',
        body:
            'Suggest a place and a time right in the chat. No more "we should '
            'meet sometime".',
      ),
      IntroSlide(
        icon: Icons.shield_rounded,
        title: 'For adults, with care',
        body:
            'For people aged 24 and over. Safety hints, easy exits and a plan '
            'you can share with a friend.',
      ),
    ],
    requiresAccount: true,
    authArtwork: const CoupleArtwork(),
    home: const AgeGate(
      child: AppShell(
        tabs: [
          ShellTab(
            label: 'Discover',
            icon: Icons.style_outlined,
            selectedIcon: Icons.style_rounded,
            page: DiscoverPage(),
          ),
          ShellTab(
            label: 'Likes',
            icon: Icons.favorite_outline_rounded,
            selectedIcon: Icons.favorite_rounded,
            page: LikesPage(),
            badge: _newLikes,
          ),
          ShellTab(
            label: 'Matches',
            icon: Icons.forum_outlined,
            selectedIcon: Icons.forum_rounded,
            page: MatchesPage(),
            badge: _unreadChats,
          ),
          ShellTab(
            label: 'Dates',
            icon: Icons.event_outlined,
            selectedIcon: Icons.event_rounded,
            page: DatesPage(),
            badge: _openDates,
          ),
          ShellTab(
            label: 'You',
            icon: Icons.person_outline_rounded,
            selectedIcon: Icons.person_rounded,
            page: YouPage(),
          ),
        ],
      ),
    ),
  );

  static int _newLikes(BuildContext context) => admirers(
    context.watch<PeopleCubit>().items,
    isBlocked: context.watch<SafetyCubit>().isBlocked,
  ).length;

  /// Chats with news, leaving out muted ones.
  static int _unreadChats(BuildContext context) {
    final safety = context.watch<SafetyCubit>();
    return matchesOf(
      context.watch<PeopleCubit>().items,
      isBlocked: safety.isBlocked,
    ).where((p) => p.unread > 0 && !safety.isMuted(p.id)).length;
  }

  /// Dates that need an answer or a look back.
  static int _openDates(BuildContext context) {
    final now = DateTime.now();
    final safety = context.watch<SafetyCubit>();
    return context
        .watch<DatesCubit>()
        .items
        .where((p) => !safety.isBlocked(p.profileId))
        .where((p) => p.canAnswer(now) || p.canReflect(now))
        .length;
  }
}
