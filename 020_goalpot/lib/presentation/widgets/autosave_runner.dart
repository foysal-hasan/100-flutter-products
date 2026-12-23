import 'package:goalpot/core/core.dart';

import '../../domain/goal.dart';
import '../../domain/rule.dart';
import '../pots.dart';

/// Books scheduled deposits that became due since the app was last open. They
/// show up in the news and the activity list.
class AutosaveRunner extends StatelessWidget {
  const AutosaveRunner({super.key, required this.child});

  final Widget child;

  static bool _isReady(CollectionState<dynamic> state) =>
      state.status == LoadStatus.ready;

  void _run(BuildContext context) {
    final goals = context.store<Goal>();
    final entries = context.store<Entry>();
    final rules = context.store<SaveRule>();
    if (![goals.state, entries.state, rules.state].every(_isReady)) return;
    final now = DateTime.now();
    for (final rule in rules.items) {
      final goal = goals.byId(rule.goalId);
      if (goal == null) continue;
      final result = rule.run(GoalProgress(goal, entries.items, now), now);
      for (final entry in result.entries) {
        if (entries.byId(entry.id) == null) entries.add(entry);
      }
      if (result.rule != rule) rules.update(result.rule);
    }
  }

  @override
  Widget build(BuildContext context) => MultiBlocListener(
    listeners: [
      BlocListener<CollectionCubit<Goal>, CollectionState<Goal>>(
        listenWhen: (a, b) => !_isReady(a) && _isReady(b),
        listener: (context, _) => _run(context),
      ),
      BlocListener<CollectionCubit<Entry>, CollectionState<Entry>>(
        listenWhen: (a, b) => !_isReady(a) && _isReady(b),
        listener: (context, _) => _run(context),
      ),
      BlocListener<CollectionCubit<SaveRule>, CollectionState<SaveRule>>(
        // Also after a rule was added or changed to start today.
        listener: (context, _) => _run(context),
      ),
    ],
    child: child,
  );
}
