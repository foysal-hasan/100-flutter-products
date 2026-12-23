import 'package:habitloop/core/core.dart';

import '../../domain/habit.dart';
import '../../domain/schedule.dart';
import '../widgets/habit_visuals.dart';

/// Breaks from all habits. Paused days neither help nor hurt.
class PausesPage extends StatelessWidget {
  const PausesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final today = context.today;
    return Scaffold(
      appBar: AppBar(title: const Text('Breaks')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add_pause',
        onPressed: () => context.sheet<void>((_) => PauseForm(today: today)),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Take a break'),
      ),
      body: CollectionView<Pause>(
        empty: const EmptyState(
          icon: Icons.beach_access_rounded,
          title: 'No breaks',
          message: 'Going away or ill? Pause everything and keep your streaks.',
        ),
        builder: (context, pauses) {
          final sorted = [...pauses]
            ..sort((a, b) => b.start.compareTo(a.start));
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            itemCount: sorted.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, i) =>
                _PauseCard(pause: sorted[i], today: today),
          );
        },
      ),
    );
  }
}

class _PauseCard extends StatelessWidget {
  const _PauseCard({required this.pause, required this.today});

  final Pause pause;
  final DateTime today;

  /// A running break ends yesterday, or disappears if it began today.
  void _endNow(BuildContext context) {
    final cubit = context.read<CollectionCubit<Pause>>();
    if (pause.start.isSameDay(today)) {
      cubit.remove(pause.id);
      context.undoToast('Break ended', () => cubit.add(pause));
      return;
    }
    cubit.update(
      Pause(
        id: pause.id,
        start: pause.start,
        end: addDays(today, -1),
        reason: pause.reason,
      ),
    );
    context.undoToast('Break ended', () => cubit.update(pause));
  }

  void _delete(BuildContext context) {
    final cubit = context.read<CollectionCubit<Pause>>()..remove(pause.id);
    context.undoToast('Break deleted', () => cubit.add(pause));
  }

  @override
  Widget build(BuildContext context) {
    final running = pause.covers(today);
    final days = daysBetween(pause.start, pause.end) + 1;
    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 10, 4, 10),
      child: Row(
        children: [
          Icon(
            Icons.beach_access_rounded,
            color: running ? context.colors.primary : context.muted,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  pause.reason.isEmpty ? 'Break' : pause.reason,
                  style: context.text.titleMedium,
                ),
                Text(
                  '${Fmt.dayMonth(pause.start)} to ${Fmt.dayMonth(pause.end)}, $days ${days == 1 ? 'day' : 'days'}',
                  style: context.text.bodyMedium?.copyWith(
                    color: context.muted,
                  ),
                ),
              ],
            ),
          ),
          if (running)
            TextButton(
              onPressed: () => _endNow(context),
              child: const Text('End now'),
            )
          else
            IconButton(
              tooltip: 'Delete break',
              onPressed: () => _delete(context),
              icon: const Icon(Icons.delete_outline_rounded),
            ),
        ],
      ),
    );
  }
}

class PauseForm extends StatefulWidget {
  const PauseForm({super.key, required this.today});

  final DateTime today;

  @override
  State<PauseForm> createState() => _PauseFormState();
}

class _PauseFormState extends State<PauseForm> {
  final _reason = TextEditingController();
  late DateTimeRange _range = DateTimeRange(
    start: widget.today,
    end: addDays(widget.today, 6),
  );

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    final picked = await showDateRangePicker(
      context: context,
      initialDateRange: _range,
      firstDate: addDays(widget.today, -60),
      lastDate: addDays(widget.today, 365),
    );
    if (picked != null && mounted) setState(() => _range = picked);
  }

  void _save() {
    context.read<CollectionCubit<Pause>>().add(
      Pause(
        id: newId(),
        start: _range.start.dateOnly,
        end: _range.end.dateOnly,
        reason: _reason.text.trim(),
      ),
    );
    context.pop<void>();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text('Take a break', style: context.text.titleLarge),
      const SizedBox(height: 4),
      Text(
        'Nothing is expected on these days. What you do anyway still counts.',
        style: context.text.bodyMedium?.copyWith(color: context.muted),
      ),
      const SizedBox(height: Gap.lg),
      OutlinedButton.icon(
        onPressed: _pick,
        icon: const Icon(Icons.date_range_rounded, size: 20),
        label: Text(
          '${Fmt.weekday(_range.start)} to ${Fmt.weekday(_range.end)}',
        ),
      ),
      const SizedBox(height: Gap.md),
      TextField(
        controller: _reason,
        maxLength: 40,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(
          labelText: 'Reason (optional)',
          hintText: 'Holiday',
        ),
      ),
      const SizedBox(height: Gap.md),
      FilledButton(onPressed: _save, child: const Text('Pause habits')),
    ],
  );
}
