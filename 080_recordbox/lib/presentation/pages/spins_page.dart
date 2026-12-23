import 'package:recordbox/core/core.dart';

import '../../domain/crate.dart';
import '../cubits/crate_actions.dart';
import '../widgets/record_tile.dart';

/// Every logged listen by day; swipe to delete.
class SpinsPage extends StatefulWidget {
  const SpinsPage({super.key});

  @override
  State<SpinsPage> createState() => _SpinsPageState();
}

class _SpinsPageState extends State<SpinsPage> {
  String? _genre;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Listening history')),
    body: CollectionView<Spin>(
      empty: const EmptyState(
        icon: Icons.history_rounded,
        title: 'No spins yet',
        message: 'Put a record on. A minute is enough to count.',
      ),
      builder: (context, spins) {
        final crate = context.watchCrate();
        final genres = {
          for (final s in spins) ?crate.record(s.recordId)?.genre,
        }.toList()..sort();
        final shown = [
          for (final spin in [...spins]..sort((a, b) => b.at.compareTo(a.at)))
            if (crate.record(spin.recordId) case final record?)
              if (_genre == null || record.genre == _genre)
                (spin: spin, record: record),
        ];
        DateTime? day;
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          children: [
            ChoiceChips<String?>(
              values: [null, ...genres],
              selected: _genre,
              labelOf: (g) => g ?? 'All',
              onSelected: (g) => setState(() => _genre = g),
            ),
            for (final (:spin, :record) in shown) ...[
              if (day != spin.at.dateOnly)
                Padding(
                  padding: const EdgeInsets.only(top: 18),
                  child: Text(
                    Fmt.pattern('EEEE, d MMMM', day = spin.at.dateOnly),
                    style: context.text.titleSmall,
                  ),
                ),
              Dismissible(
                key: ValueKey(spin.id),
                direction: DismissDirection.endToStart,
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  color: context.colors.error,
                  child: Icon(
                    Icons.delete_outline_rounded,
                    color: context.colors.onError,
                  ),
                ),
                onDismissed: (_) {
                  final cubit = context.read<CollectionCubit<Spin>>()
                    ..remove(spin.id);
                  context.undoable('Spin deleted', () => cubit.add(spin));
                },
                child: RecordTile(
                  record: record,
                  subtitle:
                      '${Fmt.time(spin.at)}, side ${spin.sides.join(', ')}, '
                      '${(spin.seconds / 60).round()} min',
                ),
              ),
            ],
          ],
        );
      },
    ),
  );
}
