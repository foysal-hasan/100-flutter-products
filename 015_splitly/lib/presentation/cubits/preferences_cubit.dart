import 'package:splitly/core/core.dart';

import '../../domain/money.dart';
import '../../domain/reminder.dart';
import '../../domain/split.dart';

class Preferences extends Equatable {
  const Preferences({
    this.currency = Currency.usd,
    this.splitMode = SplitMode.equal,
    this.tone = ReminderTone.friendly,
    this.showsArchived = false,
  });

  /// Currency of new groups.
  final Currency currency;

  /// How new expenses are split.
  final SplitMode splitMode;
  final ReminderTone tone;
  final bool showsArchived;

  @override
  List<Object?> get props => [currency, splitMode, tone, showsArchived];
}

class PreferencesCubit extends Cubit<Preferences> {
  PreferencesCubit(this._services) : super(_restore(_services));

  final AppServices _services;

  static Preferences _restore(AppServices s) {
    final p = s.preferences;
    final n = s.namespace;
    return Preferences(
      currency:
          Currency.values.asNameMap()[p.getString('$n.currency')] ??
          Currency.usd,
      splitMode:
          SplitMode.values.asNameMap()[p.getString('$n.splitMode')] ??
          SplitMode.equal,
      tone:
          ReminderTone.values.asNameMap()[p.getString('$n.tone')] ??
          ReminderTone.friendly,
      showsArchived: p.getBool('$n.showsArchived') ?? false,
    );
  }

  void set({
    Currency? currency,
    SplitMode? splitMode,
    ReminderTone? tone,
    bool? showsArchived,
  }) {
    final next = Preferences(
      currency: currency ?? state.currency,
      splitMode: splitMode ?? state.splitMode,
      tone: tone ?? state.tone,
      showsArchived: showsArchived ?? state.showsArchived,
    );
    final n = _services.namespace;
    _services.preferences
      ..setString('$n.currency', next.currency.name)
      ..setString('$n.splitMode', next.splitMode.name)
      ..setString('$n.tone', next.tone.name)
      ..setBool('$n.showsArchived', next.showsArchived);
    emit(next);
  }
}

/// When each person was last reminded, by person id.
class RemindersCubit extends Cubit<Map<String, DateTime>> {
  RemindersCubit(this._services) : super(_restore(_services));

  final AppServices _services;

  static String _key(AppServices s) => '${s.namespace}.reminders';

  static Map<String, DateTime> _restore(AppServices s) => {
    for (final entry
        in s.preferences.getStringList(_key(s)) ?? const <String>[])
      if (entry.split('|') case [final id, final date])
        id: DateTime.parse(date),
  };

  void markSent(String personId) {
    final next = {...state, personId: DateTime.now()};
    _services.preferences.setStringList(_key(_services), [
      for (final MapEntry(:key, :value) in next.entries)
        '$key|${value.toIso8601String()}',
    ]);
    emit(next);
  }
}

/// When the activity feed was last opened.
class ActivitySeenCubit extends Cubit<DateTime> {
  ActivitySeenCubit(this._services)
    : super(
        DateTime.tryParse(
              _services.preferences.getString(_key(_services)) ?? '',
            ) ??
            DateTime.now().subtract(const Duration(days: 3)),
      );

  final AppServices _services;

  static String _key(AppServices s) => '${s.namespace}.activitySeen';

  void markSeen() {
    final now = DateTime.now();
    _services.preferences.setString(_key(_services), now.toIso8601String());
    emit(now);
  }
}
