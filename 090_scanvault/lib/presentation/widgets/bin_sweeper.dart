import 'package:scanvault/core/core.dart';

import '../../domain/document.dart';
import '../cubits/prefs_cubit.dart';

/// Deletes documents whose time in the bin is over, once per launch.
class BinSweeper extends StatefulWidget {
  const BinSweeper({super.key, required this.child});

  final Widget child;

  @override
  State<BinSweeper> createState() => _BinSweeperState();
}

class _BinSweeperState extends State<BinSweeper> {
  bool _isDone = false;

  void _sweep(BuildContext context, List<ScanDocument> documents) {
    if (_isDone) return;
    _isDone = true;
    final cubit = context.read<CollectionCubit<ScanDocument>>();
    final retention = context.read<PrefsCubit>().state.retentionDays;
    final now = DateTime.now();
    for (final document in documents) {
      if (document.isDeleted && document.daysInBin(now, retention) == 0) {
        cubit.remove(document.id);
      }
    }
  }

  @override
  Widget build(BuildContext context) =>
      BlocListener<
        CollectionCubit<ScanDocument>,
        CollectionState<ScanDocument>
      >(
        listenWhen: (_, state) => state.status == LoadStatus.ready,
        listener: (context, state) => _sweep(context, state.items),
        child: widget.child,
      );
}
