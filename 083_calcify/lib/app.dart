import 'package:calcify/core/core.dart';

import 'data/repositories.dart';
import 'domain/calculation.dart';
import 'domain/formula.dart';
import 'domain/graph.dart';
import 'domain/sheet.dart';
import 'presentation/cubits/calculator_cubit.dart';
import 'presentation/cubits/palette_cubit.dart';
import 'presentation/cubits/settings_cubit.dart';
import 'presentation/pages/calculator_page.dart';
import 'presentation/pages/history_page.dart';
import 'presentation/pages/sheets_page.dart';
import 'presentation/pages/tools_page.dart';
import 'presentation/widgets/intro_art.dart';

class CalcifyApp extends StatelessWidget {
  const CalcifyApp({super.key, required this.services});

  final AppServices services;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => PaletteCubit(services),
    child: BlocBuilder<PaletteCubit, Palette>(
      builder: (context, palette) => BrandedApp(
        services: services,
        title: 'Calcify',
        brand: Brand(
          color: palette.color,
          font: BrandFont.spaceGrotesk,
          radius: 20,
          defaultMode: ThemeMode.dark,
        ),
        providers: [
          BlocProvider<SettingsCubit>(create: (_) => SettingsCubit(services)),
          BlocProvider<CollectionCubit<Calculation>>(
            lazy: false,
            create: (_) => CollectionCubit<Calculation>(
              calculationRepository(services.api),
            ),
          ),
          BlocProvider<CollectionCubit<Variable>>(
            lazy: false,
            create: (_) =>
                CollectionCubit<Variable>(variableRepository(services.api)),
          ),
          BlocProvider<CollectionCubit<Sheet>>(
            lazy: false,
            create: (_) =>
                CollectionCubit<Sheet>(sheetRepository(services.api)),
          ),
          BlocProvider<CollectionCubit<Formula>>(
            lazy: false,
            create: (_) =>
                CollectionCubit<Formula>(formulaRepository(services.api)),
          ),
          BlocProvider<CollectionCubit<Plot>>(
            lazy: false,
            create: (_) => CollectionCubit<Plot>(plotRepository(services.api)),
          ),
          BlocProvider<CalculatorCubit>(create: (_) => CalculatorCubit()),
        ],
        intro: const [
          IntroSlide(
            icon: Icons.notes_rounded,
            title: 'Write it down, it adds up',
            body:
                'Sheets mix words and sums. Change one line and everything '
                'below follows.',
            artwork: SheetArtwork(),
          ),
          IntroSlide(
            icon: Icons.show_chart_rounded,
            title: 'See the maths',
            body:
                'Plot functions, find zeros and crossings, and solve '
                'quadratics step by step.',
            artwork: GraphArtwork(),
          ),
          IntroSlide(
            icon: Icons.functions_rounded,
            title: 'Your own formulas',
            body:
                'Save the calculation you repeat, name its inputs and just '
                'fill them in.',
          ),
        ],
        home: const AppShell(
          tabs: [
            ShellTab(
              label: 'Calculator',
              icon: Icons.calculate_outlined,
              selectedIcon: Icons.calculate_rounded,
              page: CalculatorPage(),
            ),
            ShellTab(
              label: 'Sheets',
              icon: Icons.notes_rounded,
              page: SheetsPage(),
            ),
            ShellTab(
              label: 'Tools',
              icon: Icons.grid_view_outlined,
              selectedIcon: Icons.grid_view_rounded,
              page: ToolsPage(),
            ),
            ShellTab(
              label: 'History',
              icon: Icons.history_rounded,
              page: HistoryPage(),
            ),
          ],
        ),
      ),
    ),
  );
}
