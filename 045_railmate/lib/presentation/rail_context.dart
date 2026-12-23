import 'package:railmate/core/core.dart';

import '../domain/journey.dart';
import '../domain/network.dart';
import '../domain/notices.dart';
import '../domain/pass.dart';
import '../domain/ticket.dart';
import 'cubits/preferences_cubit.dart';

typedef StationCubit = CollectionCubit<Station>;
typedef LineCubit = CollectionCubit<RailLine>;
typedef TrainCubit = CollectionCubit<Train>;
typedef TicketCubit = CollectionCubit<RailTicket>;
typedef PassCubit = CollectionCubit<RailPass>;
typedef RouteCubit = CollectionCubit<SavedRoute>;

String price(int cents) => cents == 0 ? 'Free' : Fmt.money(cents / 100);
String plural(int count, String noun) => '$count $noun${count == 1 ? '' : 's'}';
String changesLabel(int changes) =>
    changes == 0 ? 'Direct' : plural(changes, 'change');

extension RailActions on BuildContext {
  /// Station name for display; falls back to the id while loading and before
  /// sign-in, where the intro already shows a timeline.
  String stationName(String id) =>
      select((StationCubit? c) => c?.byId(id)?.name) ?? id;

  Map<String, Station> watchStations() => {
    for (final s in watch<StationCubit>().items) s.id: s,
  };

  Color lineColor(String lineId) =>
      Color(select((LineCubit c) => c.byId(lineId)?.color) ?? 0xFFB91C1C);

  int get minTransfer => select((PreferencesCubit c) => c.state.pace.minutes);

  Journey? journeyOf(RailTicket ticket) =>
      ticket.journey(watch<TrainCubit>().byId);

  List<Notice> watchNotices() => noticesFor(
    tickets: watch<TicketCubit>().items,
    trains: watch<TrainCubit>().items,
    stations: watch<StationCubit>().items,
    passes: watch<PassCubit>().items,
    routes: watch<RouteCubit>().items,
    now: DateTime.now(),
    minTransfer: minTransfer,
  );

  void undoable(String message, Future<void> Function() undo) =>
      ScaffoldMessenger.of(this)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(message),
            duration: const Duration(seconds: 4),
            persist: false,
            action: SnackBarAction(label: 'Undo', onPressed: undo),
          ),
        );
}
