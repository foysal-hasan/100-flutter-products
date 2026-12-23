import 'package:keysafe/core/core.dart';

class VaultSettings extends Equatable {
  const VaultSettings({
    this.clipboardSeconds = 30,
    this.lockDelay = 0,
    this.maxAgeDays = 180,
  });

  /// How long a copied secret stays in the clipboard; 0 keeps it.
  final int clipboardSeconds;

  /// Seconds in the background before the PIN is asked again.
  final int lockDelay;

  /// Age at which the health report calls a password old.
  final int maxAgeDays;

  VaultSettings copyWith({
    int? clipboardSeconds,
    int? lockDelay,
    int? maxAgeDays,
  }) => VaultSettings(
    clipboardSeconds: clipboardSeconds ?? this.clipboardSeconds,
    lockDelay: lockDelay ?? this.lockDelay,
    maxAgeDays: maxAgeDays ?? this.maxAgeDays,
  );

  @override
  List<Object?> get props => [clipboardSeconds, lockDelay, maxAgeDays];
}

/// Persisted security preferences.
class SettingsCubit extends Cubit<VaultSettings> {
  SettingsCubit(this._services) : super(_restore(_services));

  final AppServices _services;

  static VaultSettings _restore(AppServices services) {
    final store = services.preferences;
    final n = services.namespace;
    return VaultSettings(
      clipboardSeconds: store.getInt('$n.clipboardSeconds') ?? 30,
      lockDelay: store.getInt('$n.lockDelay') ?? 0,
      maxAgeDays: store.getInt('$n.maxAgeDays') ?? 180,
    );
  }

  void save(VaultSettings next) {
    final n = _services.namespace;
    _services.preferences
      ..setInt('$n.clipboardSeconds', next.clipboardSeconds)
      ..setInt('$n.lockDelay', next.lockDelay)
      ..setInt('$n.maxAgeDays', next.maxAgeDays);
    emit(next);
  }
}
