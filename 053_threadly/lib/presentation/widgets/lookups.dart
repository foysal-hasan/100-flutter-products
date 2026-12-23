import 'package:threadly/core/core.dart';

import '../../domain/timeline.dart';
import '../../domain/writer.dart';
import '../cubits/reading_cubit.dart';
import '../safety/safety_cubit.dart';

typedef WritersCubit = CollectionCubit<Writer>;

extension WriterContext on BuildContext {
  Writer? writerOf(String id) => read<WritersCubit>().byId(id);

  /// Display name; the signed-in user's comes from the account.
  String nameOf(String id) => id == me
      ? read<AccountCubit>().state.user?.name ?? 'You'
      : writerOf(id)?.name ?? 'Unknown';

  String handleOf(String id) => writerOf(id)?.handle ?? 'unknown';

  /// Rebuilds the caller when anything that affects visibility changes.
  TimelineRules watchRules() {
    final safety = watch<SafetyCubit>();
    return TimelineRules(
      writers: watch<WritersCubit>().items,
      isBlocked: safety.isBlocked,
      isMuted: safety.isMuted,
      mutedWords: watch<ReadingCubit>().state.mutedWords,
    );
  }
}

/// `now`, `12m`, `5h`, `3d` or a date.
String shortAge(DateTime at) {
  final age = DateTime.now().difference(at);
  if (age.inMinutes < 1) return 'now';
  if (age.inHours < 1) return '${age.inMinutes}m';
  if (age.inDays < 1) return '${age.inHours}h';
  if (age.inDays < 7) return '${age.inDays}d';
  return Fmt.dayMonth(at);
}
