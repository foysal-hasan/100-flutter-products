import 'package:flutter/services.dart';
import 'package:focusdial/core/core.dart';

import '../../data/timer_store.dart';
import '../../domain/focus.dart';
import '../../domain/timer.dart';
import '../cubits/last_session_cubit.dart';
import '../cubits/prefs_cubit.dart';
import '../cubits/timer_cubit.dart';
import 'review_sheet.dart';

/// Connects the timer to the app: restores it after launch, signals phase
/// changes and asks for a review when a round ends.
class TimerHost extends StatelessWidget {
  const TimerHost({super.key, required this.store, required this.child});

  final TimerStore store;
  final Widget child;

  @override
  Widget build(BuildContext context) => MultiBlocListener(
    listeners: [
      // Waits for the log, because restoring may add a session to it.
      BlocListener<
        CollectionCubit<FocusSession>,
        CollectionState<FocusSession>
      >(
        listenWhen: (before, after) =>
            before.status == LoadStatus.loading &&
            after.status == LoadStatus.ready,
        listener: (context, _) {
          final saved = store.read();
          final timer = context.read<TimerCubit>();
          if (saved != null && timer.state.untouched) timer.restore(saved);
        },
      ),
      BlocListener<TimerCubit, TimerState>(
        listenWhen: (before, after) => before.phase != after.phase,
        listener: (context, _) {
          if (context.read<PrefsCubit>().state.haptics) {
            HapticFeedback.heavyImpact();
          }
        },
      ),
      BlocListener<LastSessionCubit, FocusSession?>(
        listener: (context, session) {
          if (session == null || !context.read<PrefsCubit>().state.review) {
            return;
          }
          context.sheet<void>((_) => ReviewSheet(session: session));
        },
      ),
    ],
    child: child,
  );
}
