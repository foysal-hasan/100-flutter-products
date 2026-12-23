import 'package:calendo/core/core.dart';

/// Persisted ids of inbox notices the user has dealt with.
class DismissedCubit extends Cubit<Set<String>> {
  DismissedCubit(this._services)
    : super(
        (_services.preferences.getStringList(_key(_services)) ?? const [])
            .toSet(),
      );

  final AppServices _services;

  static String _key(AppServices s) => '${s.namespace}.dismissed';

  void dismiss(Iterable<String> ids) => _save({...state, ...ids});

  void restore(Iterable<String> ids) => _save(state.difference(ids.toSet()));

  void _save(Set<String> ids) {
    _services.preferences.setStringList(_key(_services), ids.toList());
    emit(ids);
  }
}
