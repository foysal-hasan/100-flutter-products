import 'package:solemate/core/core.dart';

import '../../domain/notice.dart';
import '../../domain/shoe_size.dart';

class StorePreferences extends Equatable {
  const StorePreferences({
    this.sizes = SizeSystem.eu,
    this.muted = const {},
    this.read = const {},
  });

  final SizeSystem sizes;

  /// Inbox topics the shopper switched off.
  final Set<NoticeKind> muted;

  /// Ids of notices already seen.
  final Set<String> read;

  /// Older notices count as seen.
  static const freshFor = Duration(days: 7);

  bool isUnread(Notice notice, DateTime now) =>
      !read.contains(notice.id) && now.difference(notice.at) < freshFor;

  @override
  List<Object?> get props => [sizes, muted, read];
}

/// Store preferences kept on this device.
class PreferencesCubit extends Cubit<StorePreferences> {
  PreferencesCubit(this._services) : super(_restore(_services));

  final AppServices _services;

  static StorePreferences _restore(AppServices s) {
    final stored = s.preferences;
    return StorePreferences(
      sizes:
          SizeSystem.values.asNameMap()[stored.getString(
            '${s.namespace}.sizes',
          )] ??
          SizeSystem.eu,
      muted: {
        for (final name
            in stored.getStringList('${s.namespace}.muted') ?? const <String>[])
          ?NoticeKind.values.asNameMap()[name],
      },
      read: {...?stored.getStringList('${s.namespace}.read')},
    );
  }

  void setSizes(SizeSystem sizes) {
    _services.preferences.setString('${_services.namespace}.sizes', sizes.name);
    emit(StorePreferences(sizes: sizes, muted: state.muted, read: state.read));
  }

  void setMuted(NoticeKind kind, {required bool muted}) {
    final next = {...state.muted};
    muted ? next.add(kind) : next.remove(kind);
    _services.preferences.setStringList('${_services.namespace}.muted', [
      for (final kind in next) kind.name,
    ]);
    emit(StorePreferences(sizes: state.sizes, muted: next, read: state.read));
  }

  void markRead(Iterable<String> ids) {
    final next = {...state.read, ...ids};
    if (next.length == state.read.length) return;
    _services.preferences.setStringList(
      '${_services.namespace}.read',
      next.toList(),
    );
    emit(StorePreferences(sizes: state.sizes, muted: state.muted, read: next));
  }
}

extension SizeContext on BuildContext {
  /// The preferred size system; rebuilds the widget when it changes.
  SizeSystem get sizes => select((PreferencesCubit c) => c.state.sizes);
}
