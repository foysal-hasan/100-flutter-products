import 'package:timesheet_pro/core/core.dart';

import '../domain/alerts.dart';
import '../domain/invoice.dart';
import '../domain/project.dart';
import '../domain/time_entry.dart';
import '../domain/week.dart';
import 'cubits/prefs_cubit.dart';
import 'cubits/timer_cubit.dart';

/// Build-time lookups. All getters subscribe the calling widget.
extension WorkContext on BuildContext {
  WorkPrefs get prefs => watch<PrefsCubit>().state;

  List<T> all<T extends Entity>() => watch<CollectionCubit<T>>().state.items;

  T? find<T extends Entity>(String id) => watch<CollectionCubit<T>>().byId(id);

  String money(int cents, {bool whole = false}) =>
      formatMoney(cents, prefs.currency, whole: whole);

  /// Value of the billable [entries] with the user's rounding.
  int earned(Iterable<TimeEntry> entries) =>
      earningsCents(entries, all<Project>(), rounding: prefs.rounding);

  List<WorkAlert> get alerts => buildAlerts(
    now: DateTime.now(),
    entries: all<TimeEntry>(),
    projects: all<Project>(),
    invoices: all<Invoice>(),
    submissions: all<WeekSubmission>(),
    timer: watch<TimerCubit>().state,
    firstDay: prefs.weekStart,
  );

  void undoable(String message, VoidCallback onUndo) =>
      ScaffoldMessenger.of(this)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(message),
            action: SnackBarAction(label: 'Undo', onPressed: onUndo),
          ),
        );

  /// Logs the running timer, if any, then starts [projectId] when given.
  void switchTimer({String? projectId, String task = '', String note = ''}) {
    final timer = read<TimerCubit>();
    final cubit = read<CollectionCubit<TimeEntry>>();
    final logged = timer.stop();
    logged.forEach(cubit.add);
    if (logged.isNotEmpty) toast('Logged ${Fmt.clock(totalTime(logged))}');
    if (projectId != null) timer.start(projectId, task: task, note: note);
  }
}

/// [whole] drops the cents.
String formatMoney(int cents, String currency, {bool whole = false}) =>
    Fmt.money(cents / 100, symbol: currency, decimals: whole ? 0 : 2);

String countLabel(int count, String one, [String? many]) =>
    '$count ${count == 1 ? one : many ?? '${one}s'}';

const statusColors = {
  InvoiceStatus.draft: Color(0xFF64748B),
  InvoiceStatus.sent: Color(0xFF2563EB),
  InvoiceStatus.overdue: Color(0xFFDC2626),
  InvoiceStatus.paid: Color(0xFF15803D),
};
