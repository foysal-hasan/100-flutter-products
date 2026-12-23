import 'package:kidscount/core/core.dart';

import '../../domain/player.dart';
import '../family_context.dart';
import 'buddy.dart';

/// Shared layout of all games: way out, progress, buddy with the task, stage.
class GameFrame extends StatelessWidget {
  const GameFrame({
    super.key,
    required this.color,
    required this.prompt,
    required this.steps,
    required this.done,
    required this.mood,
    required this.child,
  });

  final Color color;
  final String prompt;
  final int steps;
  final int done;
  final Mood mood;
  final Widget child;

  Future<void> _leave(BuildContext context) async {
    if (done == 0) {
      context.pop<void>();
      return;
    }
    final stop = await context.confirm(
      title: 'Stop playing?',
      message: 'The stars of this game will be lost.',
      action: 'Stop',
    );
    if (stop && context.mounted) context.pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final animal = context.watchFamily().player?.animal ?? Animal.fox;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave(context);
      },
      child: Scaffold(
        backgroundColor: Color.alphaBlend(
          color.withValues(alpha: 0.10),
          context.colors.surface,
        ),
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 4, 20, 0),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: 'Stop',
                      iconSize: 30,
                      onPressed: () => _leave(context),
                      icon: const Icon(Icons.close_rounded),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(99),
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(end: steps == 0 ? 0 : done / steps),
                          duration: const Duration(milliseconds: 350),
                          builder: (_, value, _) => LinearProgressIndicator(
                            value: value,
                            minHeight: 16,
                            color: color,
                            backgroundColor: color.withValues(alpha: 0.18),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
                child: Row(
                  children: [
                    Buddy(animal, size: 84, mood: mood),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          color: context.colors.surfaceContainerLow,
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(24),
                            topRight: Radius.circular(24),
                            bottomRight: Radius.circular(24),
                            bottomLeft: Radius.circular(4),
                          ),
                        ),
                        child: Text(prompt, style: context.text.headlineSmall),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(child: child),
            ],
          ),
        ),
      ),
    );
  }
}
