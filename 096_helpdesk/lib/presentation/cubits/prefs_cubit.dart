import 'package:helpdesk/core/core.dart';

import '../../domain/people.dart';
import '../../domain/ticket.dart';

class DeskPrefs extends Equatable {
  const DeskPrefs({
    this.role = Role.lead,
    this.homeView = 'all',
    this.statusAfterReply = TicketStatus.pending,
    this.signature = '',
    this.seenAlerts = const {},
  });

  final Role role;

  /// Queue view shown at launch.
  final String homeView;
  final TicketStatus statusAfterReply;

  /// Added below every public reply.
  final String signature;
  final Set<String> seenAlerts;

  DeskPrefs copyWith({
    Role? role,
    String? homeView,
    TicketStatus? statusAfterReply,
    String? signature,
    Set<String>? seenAlerts,
  }) => DeskPrefs(
    role: role ?? this.role,
    homeView: homeView ?? this.homeView,
    statusAfterReply: statusAfterReply ?? this.statusAfterReply,
    signature: signature ?? this.signature,
    seenAlerts: seenAlerts ?? this.seenAlerts,
  );

  @override
  List<Object?> get props => [
    role,
    homeView,
    statusAfterReply,
    signature,
    seenAlerts,
  ];
}

/// Personal desk preferences, stored on this device.
class PrefsCubit extends Cubit<DeskPrefs> {
  PrefsCubit(this._services) : super(_restore(_services));

  final AppServices _services;

  static DeskPrefs _restore(AppServices s) {
    String? read(String key) =>
        s.preferences.getString('${s.namespace}.prefs.$key');
    const fallback = DeskPrefs();
    return DeskPrefs(
      role: Role.values.asNameMap()[read('role')] ?? fallback.role,
      homeView: read('homeView') ?? fallback.homeView,
      statusAfterReply:
          TicketStatus.values.asNameMap()[read('statusAfterReply')] ??
          fallback.statusAfterReply,
      signature: read('signature') ?? fallback.signature,
      seenAlerts: {
        ...?s.preferences.getStringList('${s.namespace}.prefs.seenAlerts'),
      },
    );
  }

  void save(DeskPrefs next) {
    final prefix = '${_services.namespace}.prefs';
    _services.preferences
      ..setString('$prefix.role', next.role.name)
      ..setString('$prefix.homeView', next.homeView)
      ..setString('$prefix.statusAfterReply', next.statusAfterReply.name)
      ..setString('$prefix.signature', next.signature)
      ..setStringList('$prefix.seenAlerts', next.seenAlerts.toList());
    emit(next);
  }

  void markSeen(Iterable<String> ids) =>
      save(state.copyWith(seenAlerts: {...state.seenAlerts, ...ids}));
}
