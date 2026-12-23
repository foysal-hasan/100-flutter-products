import 'package:meetcircle/core/core.dart';

import '../../domain/meetup.dart';
import '../cubits/events_cubit.dart';

/// Loading and failure states of the event collection.
class EventsView extends StatelessWidget {
  const EventsView({super.key, required this.builder});

  final Widget Function(BuildContext context, List<Meetup> events) builder;

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<EventsCubit>();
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

/// Overlapping avatars with an overflow count.
class AvatarStack extends StatelessWidget {
  const AvatarStack(this.names, {super.key, this.size = 34, this.limit = 5});

  final List<String> names;
  final double size;
  final int limit;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (final name in names.take(limit))
        Align(
          widthFactor: 0.82,
          child: Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              color: context.colors.surfaceContainerLowest,
              shape: BoxShape.circle,
            ),
            child: Avatar(name, size: size),
          ),
        ),
      if (names.length > limit)
        Padding(
          padding: const EdgeInsets.only(left: 14),
          child: Text(
            '+${names.length - limit}',
            style: context.text.labelLarge,
          ),
        ),
    ],
  );
}
