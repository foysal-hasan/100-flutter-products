import 'package:staffly/core/core.dart';

import '../../domain/access.dart';

class Preferences extends Equatable {
  const Preferences({
    this.role = Role.manager,
    this.usualBreak = 30,
    this.startRemote = false,
    this.showCelebrations = true,
    this.readNotices = const {},
  });

  final Role role;

  /// Minutes suggested when clocking out.
  final int usualBreak;

  /// Place preselected when clocking in.
  final bool startRemote;
  final bool showCelebrations;
  final Set<String> readNotices;

  Preferences copyWith({
    Role? role,
    int? usualBreak,
    bool? startRemote,
    bool? showCelebrations,
    Set<String>? readNotices,
  }) => Preferences(
    role: role ?? this.role,
    usualBreak: usualBreak ?? this.usualBreak,
    startRemote: startRemote ?? this.startRemote,
    showCelebrations: showCelebrations ?? this.showCelebrations,
    readNotices: readNotices ?? this.readNotices,
  );

  @override
  List<Object?> get props => [
    role,
    usualBreak,
    startRemote,
    showCelebrations,
    readNotices,
  ];
}

/// Persisted product preferences.
class PreferencesCubit extends Cubit<Preferences> {
  PreferencesCubit(this._services) : super(_restore(_services));

  final AppServices _services;

  static Preferences _restore(AppServices services) {
    final store = services.preferences;
    final n = services.namespace;
    return Preferences(
      role: Role.values.asNameMap()[store.getString('$n.role')] ?? Role.manager,
      usualBreak: store.getInt('$n.usualBreak') ?? 30,
      startRemote: store.getBool('$n.startRemote') ?? false,
      showCelebrations: store.getBool('$n.showCelebrations') ?? true,
      readNotices: {...?store.getStringList('$n.readNotices')},
    );
  }

  void set(Preferences next) {
    emit(next);
    final n = _services.namespace;
    _services.preferences
      ..setString('$n.role', next.role.name)
      ..setInt('$n.usualBreak', next.usualBreak)
      ..setBool('$n.startRemote', next.startRemote)
      ..setBool('$n.showCelebrations', next.showCelebrations)
      ..setStringList('$n.readNotices', next.readNotices.toList());
  }

  void markRead(Iterable<String> ids) =>
      set(state.copyWith(readNotices: {...state.readNotices, ...ids}));
}
