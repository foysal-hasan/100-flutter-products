import 'package:hydrate/core/core.dart';

import '../domain/rhythm.dart';
import '../domain/user_prefs.dart';

/// Device-only product preferences.
class PrefsStore {
  const PrefsStore(this._services);

  final AppServices _services;

  String _key(String name) => '${_services.namespace}.$name';

  UserPrefs read() {
    final p = _services.preferences;
    const d = UserPrefs();
    return UserPrefs(
      unit: VolumeUnit.values.asNameMap()[p.getString(_key('unit'))] ?? d.unit,
      rhythm: Rhythm(
        wake: p.getInt(_key('wake')) ?? d.rhythm.wake,
        sleep: p.getInt(_key('sleep')) ?? d.rhythm.sleep,
      ),
      reminders: p.getBool(_key('reminders')) ?? d.reminders,
      everyMinutes: p.getInt(_key('every')) ?? d.everyMinutes,
      skipWhenAhead: p.getBool(_key('skipAhead')) ?? d.skipWhenAhead,
      caffeineLimit: p.getInt(_key('caffeine')) ?? d.caffeineLimit,
      weightKg: p.getInt(_key('weight')) ?? d.weightKg,
      activeMinutes: p.getInt(_key('active')) ?? d.activeMinutes,
    );
  }

  Future<void> write(UserPrefs prefs) async {
    final p = _services.preferences;
    await p.setString(_key('unit'), prefs.unit.name);
    await p.setInt(_key('wake'), prefs.rhythm.wake);
    await p.setInt(_key('sleep'), prefs.rhythm.sleep);
    await p.setBool(_key('reminders'), prefs.reminders);
    await p.setInt(_key('every'), prefs.everyMinutes);
    await p.setBool(_key('skipAhead'), prefs.skipWhenAhead);
    await p.setInt(_key('caffeine'), prefs.caffeineLimit);
    await p.setInt(_key('weight'), prefs.weightKg);
    await p.setInt(_key('active'), prefs.activeMinutes);
  }
}
