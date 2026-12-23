import 'package:metricly/core/core.dart';

import '../../domain/access.dart';
import '../../domain/metric.dart';
import '../../domain/period.dart';

class BoardPrefs extends Equatable {
  const BoardPrefs({
    this.role = Role.admin,
    this.cards = defaultCards,
    this.days = 30,
    this.compare = Compare.previous,
    this.mondayFirst = true,
    this.seen = const {},
  });

  static const defaultCards = [
    Metric.revenue,
    Metric.orders,
    Metric.visitors,
    Metric.conversion,
    Metric.orderValue,
    Metric.newCustomers,
  ];

  final Role role;

  /// Metrics on the overview, in order.
  final List<Metric> cards;
  final int days;
  final Compare compare;
  final bool mondayFirst;

  /// Ids of alerts already read.
  final Set<String> seen;

  BoardPrefs copyWith({
    Role? role,
    List<Metric>? cards,
    int? days,
    Compare? compare,
    bool? mondayFirst,
    Set<String>? seen,
  }) => BoardPrefs(
    role: role ?? this.role,
    cards: cards ?? this.cards,
    days: days ?? this.days,
    compare: compare ?? this.compare,
    mondayFirst: mondayFirst ?? this.mondayFirst,
    seen: seen ?? this.seen,
  );

  @override
  List<Object?> get props => [role, cards, days, compare, mondayFirst, seen];
}

class PrefsCubit extends Cubit<BoardPrefs> {
  PrefsCubit(this._services) : super(_restore(_services));

  final AppServices _services;

  static BoardPrefs _restore(AppServices s) {
    final p = s.preferences;
    final k = '${s.namespace}.prefs';
    const fallback = BoardPrefs();
    final metrics = Metric.values.asNameMap();
    final cards = [
      for (final name in p.getStringList('$k.cards') ?? const <String>[])
        ?metrics[name],
    ];
    return BoardPrefs(
      role: Role.values.asNameMap()[p.getString('$k.role')] ?? fallback.role,
      cards: cards.isEmpty ? fallback.cards : cards,
      days: p.getInt('$k.days') ?? fallback.days,
      compare:
          Compare.values.asNameMap()[p.getString('$k.compare')] ??
          fallback.compare,
      mondayFirst: p.getBool('$k.mondayFirst') ?? fallback.mondayFirst,
      seen: {...?p.getStringList('$k.seen')},
    );
  }

  void save(BoardPrefs next) {
    final k = '${_services.namespace}.prefs';
    _services.preferences
      ..setString('$k.role', next.role.name)
      ..setStringList('$k.cards', [for (final m in next.cards) m.name])
      ..setInt('$k.days', next.days)
      ..setString('$k.compare', next.compare.name)
      ..setBool('$k.mondayFirst', next.mondayFirst)
      ..setStringList('$k.seen', next.seen.toList());
    emit(next);
  }

  void markSeen(Iterable<String> ids) =>
      save(state.copyWith(seen: {...state.seen, ...ids}));
}
