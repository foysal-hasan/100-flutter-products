import 'package:vaultbank/core/core.dart';

class Preferences extends Equatable {
  const Preferences({
    this.hideBalances = false,
    this.dailyLimit = 2500,
    this.largePayment = 300,
    this.defaultAccountId,
  });

  /// Masks every balance until the eye button is tapped.
  final bool hideBalances;

  /// Most that can be paid to other people per day.
  final double dailyLimit;

  /// Payments from this amount appear in the inbox.
  final double largePayment;

  /// Preselected account for new payments.
  final String? defaultAccountId;

  String balance(double value) => hideBalances ? '••••••' : Fmt.money(value);

  @override
  List<Object?> get props => [
    hideBalances,
    dailyLimit,
    largePayment,
    defaultAccountId,
  ];
}

class PreferencesCubit extends Cubit<Preferences> {
  PreferencesCubit(this._services) : super(_restore(_services));

  final AppServices _services;

  static Preferences _restore(AppServices s) {
    final p = s.preferences;
    final n = s.namespace;
    return Preferences(
      hideBalances: p.getBool('$n.hideBalances') ?? false,
      dailyLimit: p.getDouble('$n.dailyLimit') ?? 2500,
      largePayment: p.getDouble('$n.largePayment') ?? 300,
      defaultAccountId: p.getString('$n.defaultAccount'),
    );
  }

  void set({
    bool? hideBalances,
    double? dailyLimit,
    double? largePayment,
    String? defaultAccountId,
  }) {
    final next = Preferences(
      hideBalances: hideBalances ?? state.hideBalances,
      dailyLimit: dailyLimit ?? state.dailyLimit,
      largePayment: largePayment ?? state.largePayment,
      defaultAccountId: defaultAccountId ?? state.defaultAccountId,
    );
    final p = _services.preferences;
    final n = _services.namespace;
    p
      ..setBool('$n.hideBalances', next.hideBalances)
      ..setDouble('$n.dailyLimit', next.dailyLimit)
      ..setDouble('$n.largePayment', next.largePayment);
    if (next.defaultAccountId != null) {
      p.setString('$n.defaultAccount', next.defaultAccountId!);
    }
    emit(next);
  }
}

/// Ids of inbox notices the user has opened.
class ReadNoticesCubit extends Cubit<Set<String>> {
  ReadNoticesCubit(this._services)
    : super(
        _services.preferences.getStringList(_key(_services))?.toSet() ?? {},
      );

  final AppServices _services;

  static String _key(AppServices s) => '${s.namespace}.readNotices';

  void markRead(Iterable<String> ids) {
    final next = {...state, ...ids};
    if (next.length == state.length) return;
    _services.preferences.setStringList(_key(_services), next.toList());
    emit(next);
  }
}
