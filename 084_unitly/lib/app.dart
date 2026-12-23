import 'package:unitly/core/core.dart';

import 'data/repositories.dart';
import 'domain/catalog.dart';
import 'domain/kitchen.dart';
import 'domain/records.dart';
import 'presentation/cubits/settings_cubit.dart';
import 'presentation/pages/convert_page.dart';
import 'presentation/pages/kitchen_page.dart';
import 'presentation/pages/projects_page.dart';
import 'presentation/pages/saved_page.dart';
import 'presentation/widgets/intro_art.dart';

class UnitlyApp extends StatelessWidget {
  const UnitlyApp({super.key, required this.services});

  final AppServices services;

  @override
  Widget build(BuildContext context) => BrandedApp(
    services: services,
    title: 'Unitly',
    brand: const Brand(
      color: Color(0xFF0D8276),
      accent: Color(0xFF6366F1),
      radius: 14,
    ),
    providers: [
      BlocProvider<SettingsCubit>(create: (_) => SettingsCubit(services)),
      BlocProvider<CollectionCubit<Favourite>>(
        lazy: false,
        create: (_) =>
            CollectionCubit<Favourite>(favouriteRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Conversion>>(
        lazy: false,
        create: (_) =>
            CollectionCubit<Conversion>(conversionRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<CustomUnit>>(
        lazy: false,
        create: (_) =>
            CollectionCubit<CustomUnit>(customUnitRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Project>>(
        lazy: false,
        create: (_) =>
            CollectionCubit<Project>(projectRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Recipe>>(
        lazy: false,
        create: (_) => CollectionCubit<Recipe>(recipeRepository(services.api)),
      ),
    ],
    intro: const [
      IntroSlide(
        icon: Icons.bolt_rounded,
        title: 'Type it the way you say it',
        body:
            '"5 ft 11 in to cm" just works. So do fractions, fuel use and '
            'your own units.',
        artwork: RulerArtwork(),
      ),
      IntroSlide(
        icon: Icons.menu_book_rounded,
        title: 'Cups become grams',
        body:
            'Every ingredient has its own weight. Scale a recipe and read it '
            'in the units you own.',
        artwork: KitchenArtwork(),
      ),
      IntroSlide(
        icon: Icons.checklist_rounded,
        title: 'Add up mixed measurements',
        body:
            'Inches from the shop, metres from the plan. A project totals '
            'them in one unit.',
      ),
    ],
    home: const AppShell(
      tabs: [
        ShellTab(
          label: 'Convert',
          icon: Icons.swap_vert_rounded,
          page: ConvertPage(),
        ),
        ShellTab(
          label: 'Kitchen',
          icon: Icons.soup_kitchen_outlined,
          selectedIcon: Icons.soup_kitchen_rounded,
          page: KitchenPage(),
        ),
        ShellTab(
          label: 'Projects',
          icon: Icons.checklist_rounded,
          page: ProjectsPage(),
        ),
        ShellTab(
          label: 'Saved',
          icon: Icons.bookmark_outline_rounded,
          selectedIcon: Icons.bookmark_rounded,
          page: SavedPage(),
        ),
      ],
    ),
  );
}
