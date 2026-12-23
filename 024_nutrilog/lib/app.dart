import 'package:nutrilog/core/core.dart';

import 'data/prefs_store.dart';
import 'data/repositories.dart';
import 'domain/nutrition.dart';
import 'domain/profile.dart';
import 'domain/recipe.dart';
import 'domain/shopping.dart';
import 'presentation/cubits/prefs_cubit.dart';
import 'presentation/pages/diary_page.dart';
import 'presentation/pages/foods_page.dart';
import 'presentation/pages/insights_page.dart';
import 'presentation/pages/plan_page.dart';
import 'presentation/widgets/intro_art.dart';

class NutrilogApp extends StatelessWidget {
  const NutrilogApp({super.key, required this.services});

  final AppServices services;

  @override
  Widget build(BuildContext context) => BrandedApp(
    services: services,
    title: 'NutriLog',
    brand: const Brand(
      color: Color(0xFF65A30D),
      accent: Color(0xFFF59E0B),
      font: BrandFont.manrope,
      radius: 18,
      lightBackground: Color(0xFFFAFAF3),
      darkBackground: Color(0xFF10140B),
    ),
    requiresAccount: true,
    authArtwork: const PlateRingsArt(compact: true),
    intro: const [
      IntroSlide(
        icon: Icons.donut_large_rounded,
        title: 'See the whole plate',
        body:
            'Protein, carbs and fat close their rings as you log. One glance, no maths.',
        artwork: PlateRingsArt(),
      ),
      IntroSlide(
        icon: Icons.shopping_basket_rounded,
        title: 'Plan once, shop once',
        body:
            'Put recipes on the days ahead and the shopping list writes itself.',
        artwork: PlanArt(),
      ),
    ],
    providers: [
      BlocProvider<PrefsCubit>(create: (_) => PrefsCubit(PrefsStore(services))),
      BlocProvider<CollectionCubit<Food>>(
        lazy: false,
        create: (_) => CollectionCubit(foodRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<FoodEntry>>(
        lazy: false,
        create: (_) => CollectionCubit(entryRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Targets>>(
        lazy: false,
        create: (_) => CollectionCubit(targetsRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Recipe>>(
        lazy: false,
        create: (_) => CollectionCubit(recipeRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<SavedMeal>>(
        lazy: false,
        create: (_) => CollectionCubit(savedMealRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Workout>>(
        lazy: false,
        create: (_) => CollectionCubit(workoutRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<WeighIn>>(
        lazy: false,
        create: (_) => CollectionCubit(weighInRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<ShoppingMark>>(
        lazy: false,
        create: (_) => CollectionCubit(shoppingRepository(services.api)),
      ),
    ],
    home: const AppShell(
      tabs: [
        ShellTab(
          label: 'Diary',
          icon: Icons.restaurant_rounded,
          page: DiaryPage(),
        ),
        ShellTab(label: 'Foods', icon: Icons.search_rounded, page: FoodsPage()),
        ShellTab(
          label: 'Plan',
          icon: Icons.event_note_outlined,
          selectedIcon: Icons.event_note,
          page: PlanPage(),
        ),
        ShellTab(
          label: 'Insights',
          icon: Icons.donut_large_rounded,
          page: InsightsPage(),
        ),
      ],
    ),
  );
}
