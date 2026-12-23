import 'package:calmspace/core/core.dart';

import '../domain/user_prefs.dart';

/// Device-only product preferences.
class PrefsStore {
  const PrefsStore(this._services);

  final AppServices _services;

  String _key(String name) => '${_services.namespace}.$name';

  UserPrefs read() {
    final p = _services.preferences;
    const d = UserPrefs();
    final seen = p.getInt(_key('lettersSeen'));
    return UserPrefs(
      goalMinutes: p.getInt(_key('goal')) ?? d.goalMinutes,
      preferredMinutes: p.getInt(_key('length')) ?? d.preferredMinutes,
      grace: p.getBool(_key('grace')) ?? d.grace,
      haptics: p.getBool(_key('haptics')) ?? d.haptics,
      showCountdown: p.getBool(_key('countdown')) ?? d.showCountdown,
      lettersSeen: seen == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(seen),
    );
  }

  Future<void> write(UserPrefs prefs) async {
    final p = _services.preferences;
    await p.setInt(_key('goal'), prefs.goalMinutes);
    await p.setInt(_key('length'), prefs.preferredMinutes);
    await p.setBool(_key('grace'), prefs.grace);
    await p.setBool(_key('haptics'), prefs.haptics);
    await p.setBool(_key('countdown'), prefs.showCountdown);
    final seen = prefs.lettersSeen;
    if (seen != null) {
      await p.setInt(_key('lettersSeen'), seen.millisecondsSinceEpoch);
    }
  }
}
