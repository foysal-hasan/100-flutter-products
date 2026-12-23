import 'package:mathsprint/core/core.dart';

import 'data/mappers.dart';
import 'domain/duel.dart';
import 'domain/player.dart';
import 'domain/preset.dart';
import 'domain/run.dart';
import 'domain/trick.dart';
import 'presentation/cubits/prefs_cubit.dart';
import 'presentation/pages/progress_page.dart';
import 'presentation/pages/tables_page.dart';
import 'presentation/pages/train_page.dart';
import 'presentation/pages/tricks_page.dart';
import 'presentation/widgets/intro_artwork.dart';

const _brand = Brand(
  color: Color(0xFFEF4444),
  accent: Color(0xFF2563EB),
  font: BrandFont.spaceGrotesk,
  radius: 8,
);

class MathSprintApp extends StatelessWidget {
  const MathSprintApp({super.key, required this.services});

  final AppServices services;

  BlocProvider<CollectionCubit<T>> _collection<T extends Entity>(
    String path,
    T Function(Json json) fromJson, [
    Json Function(T item) toJson = readOnly,
  ]) => BlocProvider<CollectionCubit<T>>(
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
    title: 'MathSprint',
    brand: _brand,
    intro: const [
      IntroSlide(
        icon: Icons.timer_rounded,
        title: 'One minute, all in your head',
        body:
            'Short sprints that adapt to your level. Race against your own '
            'best run.',
        artwork: RaceArtwork(),
      ),
      IntroSlide(
        icon: Icons.grid_on_rounded,
        title: 'Conquer the times tables',
        body:
            'Every answer colours the map. Practise only the facts that still '
            'slow you down.',
        artwork: MapArtwork(),
      ),
      IntroSlide(
        icon: Icons.people_alt_rounded,
        title: 'Play against each other',
        body:
            'Put the phone on the table. Everyone gets problems at their own '
            'level.',
        artwork: DuelArtwork(),
      ),
    ],
    providers: [
      _collection<Player>('/players', playerFromJson, playerToJson),
      _collection<Run>('/runs', runFromJson, runToJson),
      _collection<Preset>('/presets', presetFromJson, presetToJson),
      _collection<DuelResult>('/duels', duelFromJson, duelToJson),
      _collection<Trick>('/tricks', trickFromJson),
      BlocProvider<PrefsCubit>(create: (_) => PrefsCubit(services)),
    ],
    home: const AppShell(
      tabs: [
        ShellTab(
          label: 'Train',
          icon: Icons.timer_outlined,
          selectedIcon: Icons.timer_rounded,
          page: TrainPage(),
        ),
        ShellTab(
          label: 'Tables',
          icon: Icons.grid_on_rounded,
          page: TablesPage(),
        ),
        ShellTab(
          label: 'Tricks',
          icon: Icons.lightbulb_outline_rounded,
          selectedIcon: Icons.lightbulb_rounded,
          page: TricksPage(),
        ),
        ShellTab(
          label: 'Progress',
          icon: Icons.query_stats_rounded,
          page: ProgressPage(),
        ),
      ],
    ),
  );
}
