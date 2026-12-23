import 'package:habitloop/core/core.dart';

import '../../domain/habit.dart';
import '../../domain/library.dart';
import '../widgets/habit_visuals.dart';
import 'habit_form_page.dart';

/// Ideas by theme. Each opens the form filled in, ready to adjust.
class LibraryPage extends StatefulWidget {
  const LibraryPage({super.key});

  @override
  State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> {
  String _theme = habitLibrary.keys.first;

  void _use(BuildContext context, HabitIdea idea, DateTime today) {
    final count = context.read<CollectionCubit<Habit>>().items.length;
    context.push<void>(
      HabitFormPage(
        draft: idea.toHabit(id: newId(), today: today, position: count),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final today = context.today;
    final existing = {
      for (final h in context.watch<CollectionCubit<Habit>>().state.items)
        h.name.toLowerCase(),
    };
    return Scaffold(
      appBar: AppBar(title: const Text('New habit')),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(Gap.lg),
        child: OutlinedButton.icon(
          onPressed: () => context.push<void>(const HabitFormPage()),
          icon: const Icon(Icons.edit_rounded, size: 20),
          label: const Text('Write my own'),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ChoiceChips<String>(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            values: habitLibrary.keys.toList(),
            selected: _theme,
            onSelected: (theme) => setState(() => _theme = theme),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              children: [
                for (final idea in habitLibrary[_theme]!)
                  _IdeaCard(
                    idea: idea,
                    added: existing.contains(idea.name.toLowerCase()),
                    onTap: () => _use(context, idea, today),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _IdeaCard extends StatelessWidget {
  const _IdeaCard({
    required this.idea,
    required this.added,
    required this.onTap,
  });

  final HabitIdea idea;
  final bool added;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = Color(idea.color);
    return Padding(
      padding: const EdgeInsets.only(bottom: Gap.md),
      child: AppCard(
        onTap: added ? null : onTap,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(idea.icon.data, color: Colors.white),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(idea.name, style: context.text.titleMedium),
                  const SizedBox(height: 2),
                  Text(
                    idea.why,
                    style: context.text.bodyMedium?.copyWith(
                      color: context.muted,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      Pill(idea.schedule.label, color: context.readable(color)),
                      if (idea.part != DayPart.anytime)
                        Pill(
                          idea.part.label,
                          icon: idea.part.icon,
                          color: context.readable(color),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            Icon(
              added ? Icons.check_circle_rounded : Icons.add_circle_outline,
              color: added ? context.colors.primary : context.muted,
              semanticLabel: added ? 'Already added' : null,
            ),
          ],
        ),
      ),
    );
  }
}
