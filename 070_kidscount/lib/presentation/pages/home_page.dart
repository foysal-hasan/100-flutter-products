import 'package:kidscount/core/core.dart';

import '../family_context.dart';
import 'map_page.dart';
import 'players_page.dart';
import 'practice_page.dart';
import 'stickers_page.dart';

/// The games, once a child is chosen.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) => context.watchFamily().player == null
      ? const PlayersPage(isRoot: true)
      : const AppShell(
          tabs: [
            ShellTab(
              label: 'Map',
              icon: Icons.map_outlined,
              selectedIcon: Icons.map_rounded,
              page: MapPage(),
            ),
            ShellTab(
              label: 'Games',
              icon: Icons.toys_outlined,
              selectedIcon: Icons.toys_rounded,
              page: PracticePage(),
            ),
            ShellTab(
              label: 'Stickers',
              icon: Icons.auto_awesome_outlined,
              selectedIcon: Icons.auto_awesome_rounded,
              page: StickersPage(),
            ),
          ],
        );
}
