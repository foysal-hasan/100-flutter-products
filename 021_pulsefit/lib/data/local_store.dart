import 'dart:convert';

import 'package:pulsefit/core/core.dart';

import '../domain/session_draft.dart';
import '../domain/units.dart';
import '../domain/user_prefs.dart';
import 'repositories.dart';

/// Device-only state: preferences and the workout in progress.
class LocalStore {
  const LocalStore(this._services);

  final AppServices _services;

  String _key(String name) => '${_services.namespace}.$name';

  UserPrefs readPrefs() {
    final p = _services.preferences;
    final seen = p.getInt(_key('inboxSeen'));
    const fallback = UserPrefs();
    return UserPrefs(
      unit:
          WeightUnit.values.asNameMap()[p.getString(_key('unit'))] ??
          fallback.unit,
      weeklyGoal: p.getInt(_key('weeklyGoal')) ?? fallback.weeklyGoal,
      autoRest: p.getBool(_key('autoRest')) ?? fallback.autoRest,
      restSeconds: p.getInt(_key('restSeconds')) ?? fallback.restSeconds,
      goalWeight: p.getDouble(_key('goalWeight')) ?? fallback.goalWeight,
      inboxSeen: seen == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(seen),
    );
  }

  Future<void> writePrefs(UserPrefs prefs) async {
    final p = _services.preferences;
    await p.setString(_key('unit'), prefs.unit.name);
    await p.setInt(_key('weeklyGoal'), prefs.weeklyGoal);
    await p.setBool(_key('autoRest'), prefs.autoRest);
    await p.setInt(_key('restSeconds'), prefs.restSeconds);
    await p.setDouble(_key('goalWeight'), prefs.goalWeight);
    final seen = prefs.inboxSeen;
    if (seen != null) {
      await p.setInt(_key('inboxSeen'), seen.millisecondsSinceEpoch);
    }
  }

  SessionDraft? readDraft() {
    final stored = _services.preferences.getString(_key('draft'));
    if (stored == null) return null;
    final json = jsonDecode(stored) as Json;
    return SessionDraft(
      program: programFromJson(json['program'] as Json),
      sets: setsFromJson(json['sets']),
      elapsed: json['elapsed'] as int,
      savedAt: DateTime.parse(json['savedAt'] as String),
    );
  }

  Future<void> writeDraft(SessionDraft? draft) async {
    if (draft == null) {
      await _services.preferences.remove(_key('draft'));
      return;
    }
    await _services.preferences.setString(
      _key('draft'),
      jsonEncode({
        'program': programToJson(draft.program),
        'sets': setsToJson(draft.sets),
        'elapsed': draft.elapsed,
        'savedAt': draft.savedAt.toIso8601String(),
      }),
    );
  }
}
