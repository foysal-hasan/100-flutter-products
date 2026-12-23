import 'package:threadly/core/core.dart';

import '../../domain/note.dart';
import '../cubits/notes_cubit.dart';

/// Loading and failure states of the note collection.
class NotesView extends StatelessWidget {
  const NotesView({super.key, required this.builder});

  final Widget Function(BuildContext context, List<Note> notes) builder;

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<NotesCubit>();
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
