import 'package:simmer/core/core.dart';

import 'data/mappers.dart';
import 'domain/cook_entry.dart';
import 'domain/cookbook.dart';
import 'domain/meal_plan.dart';
import 'domain/recipe.dart';
import 'domain/shopping.dart';
import 'presentation/cubits/preferences_cubit.dart';
import 'presentation/cubits/timers_cubit.dart';
import 'presentation/pages/kitchen_page.dart';
import 'presentation/pages/plan_page.dart';
import 'presentation/pages/recipes_page.dart';
import 'presentation/pages/shopping_page.dart';
import 'presentation/pages/today_page.dart';
import 'presentation/widgets/intro_art.dart';

class SimmerApp extends StatelessWidget {
  const SimmerApp({super.key, required this.services});

  final AppServices services;

  @override
  Widget build(BuildContext context) => BrandedApp(
    services: services,
    title: 'Simmer',
    brand: const Brand(
      color: Color(0xFFD9822B),
      accent: Color(0xFF3F7F5A),
      font: BrandFont.dmSans,
      radius: 24,
      lightBackground: Color(0xFFFBF6EE),
    ),
    providers: [
      BlocProvider<CollectionCubit<Recipe>>(
        lazy: false,
        create: (_) => CollectionCubit(recipeRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<PlannedMeal>>(
        lazy: false,
        create: (_) => CollectionCubit(mealRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<ShoppingItem>>(
        lazy: false,
        create: (_) => CollectionCubit(shoppingRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<CookEntry>>(
        lazy: false,
        create: (_) => CollectionCubit(journalRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Cookbook>>(
        lazy: false,
        create: (_) => CollectionCubit(cookbookRepository(services.api)),
      ),
      BlocProvider<TimersCubit>(create: (_) => TimersCubit()),
      BlocProvider<PreferencesCubit>(create: (_) => PreferencesCubit(services)),
    ],
    intro: const [
      IntroSlide(
        icon: Icons.restaurant_rounded,
        title: 'Recipes that respect your evening',
        body:
            'Clear steps, quantities that scale, and timers that run side by '
            'side.',
        artwork: IntroTable(),
      ),
      IntroSlide(
        icon: Icons.event_rounded,
        title: 'Plan the week, shop once',
        body:
            'Drop meals on days. The shopping list adds up onions across all '
            'of them.',
        artwork: IntroPlan(),
      ),
    ],
    requiresAccount: true,
    authArtwork: const AuthBanner(),
    home: AppShell(
      tabs: [
        const ShellTab(
          label: 'Today',
          icon: Icons.local_fire_department_outlined,
          selectedIcon: Icons.local_fire_department_rounded,
          page: TodayPage(),
        ),
        const ShellTab(
          label: 'Recipes',
          icon: Icons.menu_book_outlined,
          selectedIcon: Icons.menu_book_rounded,
          page: RecipesPage(),
        ),
        const ShellTab(
          label: 'Plan',
          icon: Icons.calendar_today_outlined,
          selectedIcon: Icons.calendar_today_rounded,
          page: PlanPage(),
        ),
        ShellTab(
          label: 'Shopping',
          icon: Icons.shopping_basket_outlined,
          selectedIcon: Icons.shopping_basket_rounded,
          page: const ShoppingPage(),
          badge: (context) => context.select(
            (CollectionCubit<ShoppingItem> c) =>
                c.items.where((i) => !i.checked).length,
          ),
        ),
        const ShellTab(
          label: 'Kitchen',
          icon: Icons.kitchen_outlined,
          selectedIcon: Icons.kitchen_rounded,
          page: KitchenPage(),
        ),
      ],
    ),
  );
}
