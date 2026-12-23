import 'package:nutrilog/core/core.dart';

import '../domain/profile.dart';
import '../domain/user_prefs.dart';

/// Device-only product preferences and body profile.
class PrefsStore {
  const PrefsStore(this._services);

  final AppServices _services;

  String _key(String name) => '${_services.namespace}.$name';

  T _enum<T extends Enum>(String key, List<T> values, T fallback) =>
      values.asNameMap()[_services.preferences.getString(_key(key))] ??
      fallback;

  UserPrefs read() {
    final p = _services.preferences;
    const d = UserPrefs();
    final seen = p.getInt(_key('highlightsSeen'));
    return UserPrefs(
      energy: _enum('energy', EnergyUnit.values, d.energy),
      mass: _enum('mass', MassUnit.values, d.mass),
      countExercise: p.getBool(_key('exercise')) ?? d.countExercise,
      goalWeight: p.getDouble(_key('goalWeight')) ?? d.goalWeight,
      highlightsSeen: seen == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(seen),
      profile: BodyProfile(
        sex: _enum('sex', Sex.values, d.profile.sex),
        age: p.getInt(_key('age')) ?? d.profile.age,
        heightCm: p.getInt(_key('height')) ?? d.profile.heightCm,
        weightKg: p.getDouble(_key('weight')) ?? d.profile.weightKg,
        activity: _enum('activity', ActivityLevel.values, d.profile.activity),
        pace: _enum('pace', Pace.values, d.profile.pace),
      ),
    );
  }

  Future<void> write(UserPrefs prefs) async {
    final p = _services.preferences;
    await p.setString(_key('energy'), prefs.energy.name);
    await p.setString(_key('mass'), prefs.mass.name);
    await p.setBool(_key('exercise'), prefs.countExercise);
    await p.setDouble(_key('goalWeight'), prefs.goalWeight);
    await p.setString(_key('sex'), prefs.profile.sex.name);
    await p.setInt(_key('age'), prefs.profile.age);
    await p.setInt(_key('height'), prefs.profile.heightCm);
    await p.setDouble(_key('weight'), prefs.profile.weightKg);
    await p.setString(_key('activity'), prefs.profile.activity.name);
    await p.setString(_key('pace'), prefs.profile.pace.name);
    final seen = prefs.highlightsSeen;
    if (seen != null) {
      await p.setInt(_key('highlightsSeen'), seen.millisecondsSinceEpoch);
    }
  }
}
