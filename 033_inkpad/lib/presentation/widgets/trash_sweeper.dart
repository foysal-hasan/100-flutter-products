import 'package:inkpad/core/core.dart';

import '../../domain/note.dart';
import '../cubits/prefs_cubit.dart';

/// Deletes trashed notes past their retention once notes have loaded.
class TrashSweeper extends StatelessWidget {
  const TrashSweeper({super.key, required this.child});

  final Widget child;

  Future<void> _sweep(BuildContext context) async {
    final cubit = context.read<CollectionCubit<Note>>();
    final days = context.read<PrefsCubit>().state.trashDays;
    for (final note in expiredTrash(cubit.items, DateTime.now(), days)) {
      await cubit.remove(note.id);
    }
  }

  @override
  Widget build(BuildContext context) =>
      BlocListener<CollectionCubit<Note>, CollectionState<Note>>(
        listenWhen: (before, after) =>
            before.status == LoadStatus.loading &&
            after.status == LoadStatus.ready,
        listener: (context, _) => _sweep(context),
        child: child,
      );
}
