import 'package:calmspace/core/core.dart';

import '../../domain/practice.dart';
import '../../domain/wellbeing.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/mood_style.dart';

/// Closes a practice: mood afterwards and an optional journal line.
class ReflectionPage extends StatefulWidget {
  const ReflectionPage({super.key, required this.sittingId});

  final String sittingId;

  @override
  State<ReflectionPage> createState() => _ReflectionPageState();
}

class _ReflectionPageState extends State<ReflectionPage> {
  final _text = TextEditingController();
  int? _after;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _done(Sitting sitting) {
    if (_after != null) {
      context.read<CollectionCubit<Sitting>>().update(
        sitting.copyWith(after: _after),
      );
    }
    if (_text.text.trim().isNotEmpty) {
      context.read<CollectionCubit<JournalEntry>>().add(
        JournalEntry(
          id: newId(),
          date: DateTime.now(),
          prompt: 'What did you notice?',
          text: _text.text.trim(),
          sittingId: sitting.id,
        ),
      );
    }
    context.pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final sittings = context.watchSittings();
    final sitting = sittings.where((s) => s.id == widget.sittingId).firstOrNull;
    if (sitting == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.cloud_off_rounded,
          title: 'This practice could not be saved',
        ),
      );
    }
    final now = DateTime.now();
    final goal = context.prefs.goalMinutes;
    final today = minutesOn(sittings, now);
    final streak = practiceStreak(sittings, now, grace: context.prefs.grace);
    final before = sitting.before;
    final lift = before == null || _after == null ? null : _after! - before;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
          children: [
            Center(
              child: ProgressRing(
                value: today / goal,
                size: 132,
                color: context.colors.tertiary,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '+${sitting.minutes}',
                      style: context.text.headlineMedium,
                    ),
                    Text('min', style: context.text.bodyMedium),
                  ],
                ),
              ),
            ),
            const SizedBox(height: Gap.xl),
            Text(
              'Well sat',
              textAlign: TextAlign.center,
              style: context.text.headlineMedium,
            ),
            const SizedBox(height: Gap.xs),
            Text(
              '${sitting.title} · $streak ${streak == 1 ? 'day' : 'days'} in a row',
              textAlign: TextAlign.center,
              style: context.text.bodyLarge?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: Gap.xxl),
            Text('How do you feel now?', style: context.text.titleMedium),
            const SizedBox(height: Gap.lg),
            LevelPicker(
              value: _after,
              onChanged: (level) => setState(() => _after = level),
            ),
            if (lift != null) ...[
              const SizedBox(height: Gap.lg),
              Text(
                lift > 0
                    ? 'Lighter than when you started.'
                    : lift == 0
                    ? 'The same as before, and that is fine.'
                    : 'Some sits stir things up. Be gentle with yourself.',
                textAlign: TextAlign.center,
                style: context.text.bodyLarge?.copyWith(
                  color: context.colors.primary,
                ),
              ),
            ],
            const SizedBox(height: Gap.xl),
            Text('What did you notice?', style: context.text.titleMedium),
            const SizedBox(height: Gap.md),
            TextField(
              controller: _text,
              minLines: 3,
              maxLines: 6,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                hintText: 'Saved to your journal',
              ),
            ),
            const SizedBox(height: Gap.xl),
            FilledButton(
              onPressed: () => _done(sitting),
              child: const Text('Done'),
            ),
          ],
        ),
      ),
    );
  }
}
