import 'package:propertypro/core/core.dart';

import '../../domain/finance.dart';

enum AppRole {
  buyer('Home buyer', 'Search, view and make offers'),
  agency('Agency desk', 'Manage listings, answer offers and viewings');

  const AppRole(this.label, this.summary);

  final String label;
  final String summary;
}

class Prefs extends Equatable {
  const Prefs({
    this.role = AppRole.buyer,
    this.profile = const BuyerProfile(),
    this.metric = false,
    this.compare = const [],
    this.seen = const {},
  });

  /// Most homes shown side by side.
  static const compareLimit = 3;

  final AppRole role;
  final BuyerProfile profile;

  /// Shows areas in square metres.
  final bool metric;
  final List<String> compare;

  /// Ids of notices already read.
  final Set<String> seen;

  bool get isAgency => role == AppRole.agency;

  Prefs copyWith({
    AppRole? role,
    BuyerProfile? profile,
    bool? metric,
    List<String>? compare,
    Set<String>? seen,
  }) => Prefs(
    role: role ?? this.role,
    profile: profile ?? this.profile,
    metric: metric ?? this.metric,
    compare: compare ?? this.compare,
    seen: seen ?? this.seen,
  );

  @override
  List<Object?> get props => [role, profile, metric, compare, seen];
}

/// Preferences and buyer finances, kept on this device only.
class PrefsCubit extends Cubit<Prefs> {
  PrefsCubit(this._services) : super(_restore(_services));

  final AppServices _services;

  static Prefs _restore(AppServices s) {
    final p = s.preferences;
    final k = '${s.namespace}.prefs';
    const profile = BuyerProfile();
    return Prefs(
      role: AppRole.values.asNameMap()[p.getString('$k.role')] ?? AppRole.buyer,
      metric: p.getBool('$k.metric') ?? false,
      compare: p.getStringList('$k.compare') ?? const [],
      seen: {...?p.getStringList('$k.seen')},
      profile: BuyerProfile(
        income: p.getInt('$k.income') ?? profile.income,
        debts: p.getInt('$k.debts') ?? profile.debts,
        savings: p.getInt('$k.savings') ?? profile.savings,
        rate: p.getDouble('$k.rate') ?? profile.rate,
        years: p.getInt('$k.years') ?? profile.years,
      ),
    );
  }

  void save(Prefs next) {
    final k = '${_services.namespace}.prefs';
    _services.preferences
      ..setString('$k.role', next.role.name)
      ..setBool('$k.metric', next.metric)
      ..setStringList('$k.compare', next.compare)
      ..setStringList('$k.seen', next.seen.toList())
      ..setInt('$k.income', next.profile.income)
      ..setInt('$k.debts', next.profile.debts)
      ..setInt('$k.savings', next.profile.savings)
      ..setDouble('$k.rate', next.profile.rate)
      ..setInt('$k.years', next.profile.years);
    emit(next);
  }

  void setProfile(BuyerProfile profile) =>
      save(state.copyWith(profile: profile));

  void markSeen(Iterable<String> ids) =>
      save(state.copyWith(seen: {...state.seen, ...ids}));

  /// Returns false when the comparison is already full.
  bool toggleCompare(String id) {
    final ids = state.compare;
    if (!ids.contains(id) && ids.length >= Prefs.compareLimit) return false;
    save(
      state.copyWith(
        compare: ids.contains(id)
            ? ids.where((x) => x != id).toList()
            : [...ids, id],
      ),
    );
    return true;
  }
}
