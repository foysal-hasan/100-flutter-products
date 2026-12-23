import 'package:fastwindow/core/core.dart';

import '../../domain/fast.dart';
import '../../domain/intake.dart';
import '../widgets/fast_context.dart';
import '../widgets/fast_ring.dart';
import '../widgets/layout.dart';
import '../widgets/meal_tile.dart';
import 'fast_form_page.dart';

/// One finished fast with its notes and the first meals after it.
class FastPage extends StatelessWidget {
  const FastPage({super.key, required this.fastId});

  final String fastId;

  @override
  Widget build(BuildContext context) {
    final fasts = context.fasts;
    final fast = fasts.where((f) => f.id == fastId).firstOrNull;
    final end = fast?.end;
    if (fast == null || end == null) return const Scaffold();
    final length = fast.elapsed(end);
    final reached = fast.reachedGoal(end);
    final notes = context.fastNotes.where((n) => n.fastId == fastId).toList()
      ..sort((a, b) => a.at.compareTo(b.at));
    final meals =
        context.meals
            .where(
              (m) =>
                  !m.at.isBefore(end) &&
                  m.at.difference(end) < const Duration(hours: 12),
            )
            .toList()
          ..sort((a, b) => a.at.compareTo(b.at));
    final water = context.drinks
        .where((d) => d.at.isAfter(fast.start) && d.at.isBefore(end))
        .fold(0, (sum, d) => sum + d.ml);
    return Scaffold(
      appBar: AppBar(
        title: Text(Fmt.weekday(end)),
        actions: [
          IconButton(
            tooltip: 'Edit fast',
            onPressed: () => context.push<void>(FastFormPage.edit(fast)),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Delete fast',
            onPressed: () => context
              ..removeWithUndo<Fast>(fast, 'Fast deleted')
              ..pop<void>(),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
        children: [
          Center(
            child: FastRing(
              size: 220,
              progress: fast.progress(end),
              isEating: reached,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(formatHours(length), style: context.text.headlineMedium),
                  Text('of ${fast.goalHours} hours'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),
          AppCard(
            child: MetricGrid(
              metrics: [
                Metric(
                  label: Fmt.weekday(fast.start),
                  value: Fmt.time(fast.start),
                ),
                Metric(label: Fmt.weekday(end), value: Fmt.time(end)),
                Metric(
                  label: 'Water',
                  value: water == 0
                      ? '--'
                      : context.prefs.waterUnit.format(water),
                ),
              ],
            ),
          ),
          if (fast.feeling != null || fast.note.isNotEmpty) ...[
            const SizedBox(height: 12),
            AppCard(
              child: Row(
                spacing: 14,
                children: [
                  if (fast.feeling case final feeling?)
                    Icon(
                      feelingIcon(feeling),
                      size: 40,
                      color: feelingColor(feeling),
                    ),
                  Expanded(
                    child: Text(
                      fast.note.isEmpty
                          ? 'It felt ${fast.feeling!.label.toLowerCase()}'
                          : fast.note,
                      style: context.text.bodyLarge,
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (notes.isNotEmpty) ...[
            const SectionHeader('Along the way'),
            for (final note in notes) _NoteRow(note: note, fast: fast),
          ],
          if (meals.isNotEmpty) ...[
            const SectionHeader('Then you had'),
            for (final Meal meal in meals.take(3)) MealTile(meal: meal),
          ],
        ],
      ),
    );
  }
}

class _NoteRow extends StatelessWidget {
  const _NoteRow({required this.note, required this.fast});

  final FastNote note;
  final Fast fast;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(
      spacing: 12,
      children: [
        SizedBox(
          width: 66,
          child: Text(
            formatHours(note.at.difference(fast.start)),
            style: context.text.labelLarge,
          ),
        ),
        Icon(feelingIcon(note.feeling), color: feelingColor(note.feeling)),
        Expanded(
          child: Text(note.text.isEmpty ? note.feeling.label : note.text),
        ),
        IconButton(
          tooltip: 'Delete note',
          onPressed: () =>
              context.removeWithUndo<FastNote>(note, 'Note deleted'),
          icon: const Icon(Icons.close_rounded, size: 18),
        ),
      ],
    ),
  );
}
