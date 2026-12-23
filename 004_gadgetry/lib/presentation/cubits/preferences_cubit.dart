import 'package:gadgetry/core/core.dart';

import '../../domain/gadget.dart';
import '../../domain/matching.dart' as matching;
import '../../domain/notice.dart';

class StorePreferences extends Equatable {
  const StorePreferences({
    this.priorities = const {Trait.battery, Trait.portability},
    this.compared = const [],
    this.prefersInstalments = false,
    this.muted = const {},
    this.read = const {},
  });

  /// Traits that weigh more in the match score.
  final Set<Trait> priorities;

  /// Gadget ids on the comparison table, oldest first.
  final List<String> compared;

  /// Opens checkout with monthly payments selected.
  final bool prefersInstalments;
  final Set<NoticeKind> muted;

  /// Ids of inbox messages already seen.
  final Set<String> read;

  StorePreferences copyWith({
    Set<Trait>? priorities,
    List<String>? compared,
    bool? prefersInstalments,
    Set<NoticeKind>? muted,
    Set<String>? read,
  }) => StorePreferences(
    priorities: priorities ?? this.priorities,
    compared: compared ?? this.compared,
    prefersInstalments: prefersInstalments ?? this.prefersInstalments,
    muted: muted ?? this.muted,
    read: read ?? this.read,
  );

  @override
  List<Object?> get props => [
    priorities,
    compared,
    prefersInstalments,
    muted,
    read,
  ];
}

/// Store preferences and the comparison table, kept on this device.
class PreferencesCubit extends Cubit<StorePreferences> {
  PreferencesCubit(this._services) : super(_restore(_services));

  final AppServices _services;

  String _key(String name) => '${_services.namespace}.$name';

  static StorePreferences _restore(AppServices s) {
    const fallback = StorePreferences();
    List<String>? list(String name) =>
        s.preferences.getStringList('${s.namespace}.$name');
    final traits = Trait.values.asNameMap();
    final kinds = NoticeKind.values.asNameMap();
    return StorePreferences(
      priorities: switch (list('priorities')) {
        null => fallback.priorities,
        final names => {for (final name in names) ?traits[name]},
      },
      compared: list('compared') ?? fallback.compared,
      prefersInstalments:
          s.preferences.getBool('${s.namespace}.instalments') ??
          fallback.prefersInstalments,
      muted: {
        for (final name in list('muted') ?? const <String>[]) ?kinds[name],
      },
      read: {...?list('read')},
    );
  }

  void _store(String name, Iterable<String> values) =>
      _services.preferences.setStringList(_key(name), values.toList());

  void setPriorities(Set<Trait> priorities) {
    _store('priorities', priorities.map((t) => t.name));
    emit(state.copyWith(priorities: priorities));
  }

  /// Adds or removes a gadget. Products of another category replace the table,
  /// because their specs cannot be compared.
  void toggleCompared(String gadgetId, {bool startOver = false}) =>
      _setCompared(
        matching.toggleCompared(
          startOver ? const [] : state.compared,
          gadgetId,
        ),
      );

  void clearCompared() => _setCompared(const []);

  void _setCompared(List<String> ids) {
    _store('compared', ids);
    emit(state.copyWith(compared: ids));
  }

  void setInstalments({required bool isPreferred}) {
    _services.preferences.setBool(_key('instalments'), isPreferred);
    emit(state.copyWith(prefersInstalments: isPreferred));
  }

  void setMuted(NoticeKind kind, {required bool isMuted}) {
    final muted = {...state.muted};
    isMuted ? muted.add(kind) : muted.remove(kind);
    _store('muted', muted.map((k) => k.name));
    emit(state.copyWith(muted: muted));
  }

  void markRead(Iterable<String> ids) {
    final read = {...state.read, ...ids};
    if (read.length == state.read.length) return;
    _store('read', read);
    emit(state.copyWith(read: read));
  }
}
