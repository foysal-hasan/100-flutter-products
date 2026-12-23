import 'package:kidscount/core/core.dart';

import '../../domain/player.dart';
import '../cubits/settings_cubit.dart';
import '../family_context.dart';
import '../widgets/buddy.dart';
import 'gate_page.dart';

/// Shown when the play time of the day is used up.
class BreakPage extends StatelessWidget {
  const BreakPage({super.key});

  Future<void> _extend(BuildContext context) async {
    if (!await GatePage.ask(context) || !context.mounted) return;
    final family = context.readFamily();
    final player = family.player;
    if (player == null) return;
    await context.read<FamilySettingsCubit>().save(
      family.settings.withExtra(10, family.playedToday(player.id), family.now),
    );
    if (!context.mounted) return;
    context
      ..pop<void>()
      ..toast('10 more minutes today');
  }

  @override
  Widget build(BuildContext context) {
    final player = context.watchFamily().player;
    return Scaffold(
      backgroundColor: const Color(0xFF312E81),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: Column(
              children: [
                const Icon(Icons.nightlight_round, size: 64, color: Play.star),
                const SizedBox(height: 12),
                Buddy(player?.animal ?? Animal.fox, size: 180),
                const SizedBox(height: 24),
                Text(
                  'Time for a break',
                  textAlign: TextAlign.center,
                  style: context.text.displaySmall?.copyWith(
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'You played enough today, ${player?.name ?? 'friend'}. What can you count around you?',
                  textAlign: TextAlign.center,
                  style: context.text.titleLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 32),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: Play.star,
                    foregroundColor: const Color(0xFF451A03),
                    minimumSize: const Size(200, 60),
                  ),
                  onPressed: () => context.pop<void>(),
                  child: const Text('Bye bye'),
                ),
                const SizedBox(height: 12),
                TextButton(
                  style: TextButton.styleFrom(foregroundColor: Colors.white),
                  onPressed: () => _extend(context),
                  child: const Text('Grown-ups: 10 more minutes'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
