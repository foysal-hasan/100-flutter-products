import 'package:metricly/core/core.dart';

import '../domain/access.dart';
import '../domain/metric.dart';
import '../domain/period.dart';
import 'cubits/prefs_cubit.dart';
import '../domain/alert.dart';

/// Results and workspace settings shared by every page. Use [Board.watch] in
/// `build` and [Board.read] in callbacks.
class Board {
  Board._(this.stats, this.rules, this.prefs, this.myName);

  factory Board.watch(BuildContext context) => Board._(
    context.watch<CollectionCubit<DailyStat>>().items,
    context.watch<CollectionCubit<AlertRule>>().items,
    context.watch<PrefsCubit>().state,
    context.watch<AccountCubit>().state.user?.name ?? 'You',
  );

  factory Board.read(BuildContext context) => Board._(
    context.read<CollectionCubit<DailyStat>>().items,
    context.read<CollectionCubit<AlertRule>>().items,
    context.read<PrefsCubit>().state,
    context.read<AccountCubit>().state.user?.name ?? 'You',
  );

  final List<DailyStat> stats;
  final List<AlertRule> rules;
  final BoardPrefs prefs;
  final String myName;

  bool can(Permission permission) => prefs.role.can(permission);

  /// Last day with complete data.
  late final DateTime lastDay = stats.isEmpty
      ? addDays(DateTime.now(), -1)
      : stats.map((s) => s.date).reduce((a, b) => a.isAfter(b) ? a : b);

  late final DateTime firstDay = stats.isEmpty
      ? lastDay
      : stats.map((s) => s.date).reduce((a, b) => a.isBefore(b) ? a : b);

  /// Alerts of the last 30 days, newest first.
  late final List<AlertHit> hits = [
    for (final r in rules)
      if (r.isOn) ...r.hits(stats, Period.lastDays(30, lastDay)),
  ]..sort((a, b) => b.date.compareTo(a.date));

  int get unseenHits => hits.where((h) => !prefs.seen.contains(h.id)).length;

  /// Values for a chart; cut-off weeks and months are left out because they
  /// would look like a drop.
  List<Point> line(
    Metric metric,
    Period period, {
    Channel? channel,
    Device? device,
    Grain grain = Grain.day,
  }) => series(
    inPeriod(stats, period, channel: channel, device: device),
    metric,
    period,
    grain: grain,
    mondayFirst: prefs.mondayFirst,
    wholeOnly: true,
  );
}

/// Channel colours, checked for colour-blind separation in this order. They
/// follow the channel, never its rank.
Color channelColor(BuildContext context, Channel channel) {
  final dark = Theme.of(context).brightness == Brightness.dark;
  return switch (channel) {
    Channel.organic => Color(dark ? 0xFF7174F5 : 0xFF6366F1),
    Channel.paid => Color(dark ? 0xFFD55181 : 0xFFDB2777),
    Channel.referral => Color(dark ? 0xFFC98500 : 0xFFD97706),
    Channel.email => Color(dark ? 0xFF199E8E : 0xFF0D9488),
  };
}

extension BoardActions on BuildContext {
  void audit(String text) => read<CollectionCubit<AuditEntry>>().add(
    AuditEntry(
      id: newId(),
      at: DateTime.now(),
      actor: Board.read(this).myName,
      text: text,
    ),
  );

  /// Creates or updates [item] and records it.
  void store<T extends Entity>(
    T item, {
    required bool isNew,
    required String log,
  }) {
    final cubit = read<CollectionCubit<T>>();
    isNew ? cubit.add(item) : cubit.update(item);
    audit(log);
  }

  void removeWithUndo<T extends Entity>(T item, String name) {
    final cubit = read<CollectionCubit<T>>()..remove(item.id);
    audit('deleted $name');
    ScaffoldMessenger.of(this)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('Deleted'),
          duration: const Duration(seconds: 4),
          persist: false,
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () {
              cubit.add(item);
              if (mounted) audit('restored $name');
            },
          ),
        ),
      );
  }
}
