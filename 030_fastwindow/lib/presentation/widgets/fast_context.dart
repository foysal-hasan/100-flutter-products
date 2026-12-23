import 'package:fastwindow/core/core.dart';

import '../../domain/challenge.dart';
import '../../domain/fast.dart';
import '../../domain/intake.dart';
import '../../domain/schedule.dart';
import '../../domain/updates.dart';
import '../cubits/prefs_cubit.dart';

/// Live domain data for build methods.
extension FastContext on BuildContext {
  FastPrefs get prefs => watch<PrefsCubit>().state;
  List<Fast> get fasts => watch<CollectionCubit<Fast>>().items;
  List<FastNote> get fastNotes => watch<CollectionCubit<FastNote>>().items;
  List<DayPlan> get schedule => watch<CollectionCubit<DayPlan>>().items;
  List<Drink> get drinks => watch<CollectionCubit<Drink>>().items;
  List<Meal> get meals => watch<CollectionCubit<Meal>>().items;
  List<Challenge> get challenges => watch<CollectionCubit<Challenge>>().items;

  List<FastUpdate> get updates => buildUpdates(
    fasts: fasts,
    schedule: schedule,
    drinks: drinks,
    meals: meals,
    challenges: challenges,
    waterGoal: prefs.waterGoal,
    now: DateTime.now(),
  );

  List<DateTime> hitsOf(Challenge challenge) => challengeHits(
    challenge,
    fasts: fasts,
    drinks: drinks,
    meals: meals,
    waterGoal: prefs.waterGoal,
  );
}

const waterColor = Color(0xFF2E90D1);

Color feelingColor(Feeling feeling) => const [
  Color(0xFFB4483F),
  Color(0xFFD9803C),
  Color(0xFFD1A52C),
  Color(0xFF6FA84B),
  Color(0xFF2F9E77),
][feeling.index];

IconData feelingIcon(Feeling feeling) => const [
  Icons.sentiment_very_dissatisfied_rounded,
  Icons.sentiment_dissatisfied_rounded,
  Icons.sentiment_neutral_rounded,
  Icons.sentiment_satisfied_rounded,
  Icons.sentiment_very_satisfied_rounded,
][feeling.index];

/// `20:00` for 1200 minutes after midnight.
String clockOf(int minutes) => Fmt.time(DateTime(2000, 1, 1, 0, minutes));

/// Five faces to choose from. Tapping the selected one clears it.
class FeelingPicker extends StatelessWidget {
  const FeelingPicker({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final Feeling? selected;
  final ValueChanged<Feeling?> onSelected;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 8,
    children: [
      for (final feeling in Feeling.values)
        Expanded(
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => onSelected(feeling == selected ? null : feeling),
            child: Ink(
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: feeling == selected
                    ? feelingColor(feeling).withValues(alpha: 0.18)
                    : context.colors.surfaceContainerLow,
                border: Border.all(
                  color: feeling == selected
                      ? feelingColor(feeling)
                      : context.colors.outlineVariant,
                  width: feeling == selected ? 2 : 1,
                ),
              ),
              child: Column(
                spacing: 4,
                children: [
                  Icon(
                    feelingIcon(feeling),
                    size: 30,
                    color: feelingColor(feeling),
                  ),
                  Text(feeling.label, style: context.text.labelSmall),
                ],
              ),
            ),
          ),
        ),
    ],
  );
}
