import 'package:amora/core/core.dart';

import '../../domain/profile.dart';
import '../cubits/people_cubit.dart';

/// Loading and failure states of the people collection.
class PeopleView extends StatelessWidget {
  const PeopleView({super.key, required this.builder});

  final Widget Function(BuildContext context, List<Profile> people) builder;

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<PeopleCubit>();
    final state = cubit.state;
    return switch (state.status) {
      LoadStatus.loading when state.items.isEmpty => const Center(
        child: CircularProgressIndicator(strokeWidth: 3),
      ),
      LoadStatus.failure when state.items.isEmpty => EmptyState(
        icon: Icons.cloud_off_rounded,
        title: 'Could not load',
        message: state.error,
        actionLabel: 'Try again',
        onAction: cubit.load,
      ),
      _ => builder(context, state.items),
    };
  }
}
