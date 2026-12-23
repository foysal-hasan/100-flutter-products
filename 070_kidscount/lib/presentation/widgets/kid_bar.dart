import 'package:kidscount/core/core.dart';

import '../../domain/player.dart';
import '../family_context.dart';
import '../pages/gate_page.dart';
import '../pages/parent_page.dart';
import '../pages/players_page.dart';
import 'buddy.dart';
import 'star_row.dart';

/// Bar of the children's screens: who plays, stars, and the way to the
/// parents' area behind the gate.
class KidBar extends StatelessWidget implements PreferredSizeWidget {
  const KidBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(68);

  Future<void> _openParents(BuildContext context) async {
    if (await GatePage.ask(context) && context.mounted) {
      await context.push<void>(const ParentPage());
    }
  }

  @override
  Widget build(BuildContext context) {
    final family = context.watchFamily();
    final player = family.player;
    return AppBar(
      toolbarHeight: 68,
      titleSpacing: 8,
      title: InkWell(
        borderRadius: BorderRadius.circular(99),
        onTap: () => context.push<void>(const PlayersPage()),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 4, 14, 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Buddy(player?.animal ?? Animal.fox, size: 50),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  player?.name ?? '',
                  overflow: TextOverflow.ellipsis,
                  style: context.text.headlineSmall,
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        StarPurse(family.stars),
        IconButton(
          tooltip: 'For parents',
          onPressed: () => _openParents(context),
          icon: const Icon(Icons.lock_outline_rounded),
        ),
        const SizedBox(width: 4),
      ],
    );
  }
}
