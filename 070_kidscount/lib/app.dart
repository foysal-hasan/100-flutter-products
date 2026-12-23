import 'package:kidscount/core/core.dart';

import 'data/repositories.dart';
import 'domain/level.dart';
import 'domain/player.dart';
import 'domain/session.dart';
import 'domain/sticker.dart';
import 'presentation/cubits/settings_cubit.dart';
import 'presentation/pages/home_page.dart';
import 'presentation/widgets/intro_artwork.dart';

class KidscountApp extends StatelessWidget {
  const KidscountApp({super.key, required this.services});

  final AppServices services;

  @override
  Widget build(BuildContext context) => BrandedApp(
    services: services,
    title: 'KidsCount',
    brand: const Brand(
      color: Color(0xFFDB2777),
      accent: Color(0xFFFBBF24),
      font: BrandFont.outfit,
      radius: 32,
      lightBackground: Color(0xFFFFF5FA),
    ),
    intro: const [
      IntroSlide(
        icon: Icons.toys_rounded,
        title: 'Numbers are friends',
        body:
            'Ten kinds of games for ages 3 to 7, from counting apples to first sums.',
        artwork: FriendsArtwork(),
      ),
      IntroSlide(
        icon: Icons.family_restroom_rounded,
        title: 'You see what sticks',
        body:
            'A report for parents with strengths, tricky tasks and ideas for offline play.',
        artwork: ReportArtwork(),
      ),
      IntroSlide(
        icon: Icons.shield_rounded,
        title: 'Safe by design',
        body:
            'No ads, no purchases, no links. A daily limit ends the game kindly.',
      ),
    ],
    providers: [
      BlocProvider<CollectionCubit<Player>>(
        lazy: false,
        create: (_) => CollectionCubit(playerRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Level>>(
        lazy: false,
        create: (_) => CollectionCubit(levelRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Session>>(
        lazy: false,
        create: (_) => CollectionCubit(sessionRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<OwnedSticker>>(
        lazy: false,
        create: (_) => CollectionCubit(stickerRepository(services.api)),
      ),
      BlocProvider<FamilySettingsCubit>(
        create: (_) => FamilySettingsCubit(services),
      ),
    ],
    home: const HomePage(),
  );
}
