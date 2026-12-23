import 'package:moodlight/core/core.dart';

import '../../domain/activity.dart';
import '../../domain/calm.dart';
import '../../domain/moments.dart';
import '../../domain/mood_entry.dart';
import '../../domain/reflection.dart';
import '../cubits/prefs_cubit.dart';

/// Live domain data for build methods.
extension MoodContext on BuildContext {
  /// Defaults apply before sign-in, where the intro already draws moods.
  MoodPrefs get prefs => watch<PrefsCubit?>()?.state ?? const MoodPrefs();
  List<MoodEntry> get entries => watch<CollectionCubit<MoodEntry>>().items;
  List<Activity> get activities => watch<CollectionCubit<Activity>>().items;
  List<Goal> get goals => watch<CollectionCubit<Goal>>().items;
  List<Reflection> get reflections =>
      watch<CollectionCubit<Reflection>>().items;
  List<CalmSession> get sessions => watch<CollectionCubit<CalmSession>>().items;
  List<SupportItem> get supportPlan =>
      watch<CollectionCubit<SupportItem>>().items;

  Activity? activity(String id) => watch<CollectionCubit<Activity>>().byId(id);

  Color moodColor(Mood mood) => Color(prefs.palette.colors[mood.index]);

  List<Moment> get moments => buildMoments(
    entries: entries,
    goals: goals,
    activities: activities,
    now: DateTime.now(),
  );
}

/// Icons a user can pick for an activity.
const activityIcons = <String, IconData>{
  'group': Icons.groups_rounded,
  'home': Icons.home_rounded,
  'heart': Icons.favorite_rounded,
  'pet': Icons.pets_rounded,
  'run': Icons.directions_run_rounded,
  'bike': Icons.directions_bike_rounded,
  'swim': Icons.pool_rounded,
  'leaf': Icons.eco_rounded,
  'moon': Icons.bedtime_rounded,
  'food': Icons.restaurant_rounded,
  'coffee': Icons.coffee_rounded,
  'music': Icons.music_note_rounded,
  'book': Icons.auto_stories_rounded,
  'spa': Icons.self_improvement_rounded,
  'game': Icons.sports_esports_rounded,
  'art': Icons.palette_rounded,
  'film': Icons.movie_rounded,
  'work': Icons.work_rounded,
  'school': Icons.school_rounded,
  'alarm': Icons.alarm_rounded,
  'cart': Icons.shopping_bag_rounded,
  'clean': Icons.cleaning_services_rounded,
  'plane': Icons.flight_rounded,
  'health': Icons.medical_services_rounded,
};

IconData activityIcon(Activity activity) =>
    activityIcons[activity.icon] ?? Icons.star_rounded;
