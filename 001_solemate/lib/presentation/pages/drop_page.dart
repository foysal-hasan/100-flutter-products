import 'package:solemate/core/core.dart';

import '../../domain/drop.dart';
import '../../domain/sneaker.dart';
import '../cubits/preferences_cubit.dart';
import '../widgets/countdown.dart';
import '../widgets/drop_actions.dart';
import '../widgets/drop_card.dart';
import 'drops_page.dart';

class DropPage extends StatefulWidget {
  const DropPage({super.key, required this.dropId});

  final String dropId;

  @override
  State<DropPage> createState() => _DropPageState();
}

class _DropPageState extends State<DropPage> {
  @override
  Widget build(BuildContext context) {
    final drop = context.watch<CollectionCubit<Drop>>().byId(widget.dropId);
    final shoe = context.watch<CollectionCubit<Sneaker>>().byId(
      drop?.sneakerId ?? '',
    );
    if (drop == null || shoe == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.event_busy_outlined,
          title: 'This drop was withdrawn',
        ),
      );
    }
    final now = DateTime.now();
    final phase = drop.phaseAt(now);
    final entry = context.watch<CollectionCubit<DropEntry>>().byId(drop.id);
    return Scaffold(
      appBar: AppBar(
        title: Text('${drop.kind.label} drop'),
        actions: [
          if (phase == DropPhase.upcoming) ReminderButton(drop),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          DropPoster(shoe: shoe, height: 252),
          const SizedBox(height: Gap.lg),
          _Clock(drop, entry: entry, onDone: () => setState(() {})),
          const SizedBox(height: Gap.xl),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: Gap.md,
            children: [
              Expanded(
                child: Text(shoe.name, style: context.text.headlineSmall),
              ),
              Text(
                Fmt.money(shoe.price, decimals: 0),
                style: context.text.headlineSmall?.copyWith(
                  color: context.colors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${shoe.brand}, ${shoe.colorway}. ${drop.pairs} pairs.',
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          if (entry != null) ...[
            const SizedBox(height: Gap.lg),
            _EntryCard(drop, entry),
          ],
          const SizedBox(height: Gap.lg),
          Text(drop.story, style: context.text.bodyLarge),
          const SectionHeader('How it works'),
          for (final (i, step) in _steps(drop).indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: Gap.md),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: Gap.md,
                children: [
                  SizedBox(
                    width: 20,
                    child: Text(
                      '${i + 1}',
                      style: context.text.titleMedium?.copyWith(
                        color: context.colors.primary,
                      ),
                    ),
                  ),
                  Expanded(child: Text(step, style: context.text.bodyMedium)),
                ],
              ),
            ),
        ],
      ),
      bottomNavigationBar: DropActions(drop: drop, shoe: shoe, entry: entry),
    );
  }

  static List<String> _steps(Drop drop) {
    String at(DateTime date) => '${Fmt.weekday(date)} at ${Fmt.time(date)}';
    return switch (drop.kind) {
      DropKind.draw => [
        'Enter once with your size before ${at(drop.closesAt)}.',
        'Winners are drawn at ${Fmt.time(drop.resultsAt)}, an hour after '
            'closing.',
        'A winning pair is reserved for you for 24 hours. No payment is taken '
            'before that.',
      ],
      DropKind.release => [
        'Sale opens ${at(drop.opensAt)}.',
        'Choose a size and check out. One pair per person.',
        'The sale ends ${at(drop.closesAt)} or when the last pair goes.',
      ],
    };
  }
}

class _Clock extends StatelessWidget {
  const _Clock(this.drop, {required this.entry, required this.onDone});

  final Drop drop;
  final DropEntry? entry;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final isWinner = entry?.statusAt(drop, now) == EntryStatus.won;
    final (label, until) = isWinner
        ? ('Reserved for you, buy within', entry!.buyBefore(drop))
        : switch (drop.phaseAt(now)) {
            DropPhase.upcoming => ('Opens in', drop.opensAt),
            DropPhase.open => ('Closes in', drop.closesAt),
            DropPhase.closed when now.isBefore(drop.resultsAt) => (
              'Results in',
              drop.resultsAt,
            ),
            DropPhase.closed => ('Closed ${Fmt.date(drop.closesAt)}', null),
          };
    final style = context.text.bodyMedium?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      child: Row(
        spacing: Gap.sm,
        children: [
          Expanded(child: Text(label, style: style)),
          if (until != null)
            Countdown(
              key: ValueKey(until),
              until: until,
              onDone: onDone,
              builder: (context, left) => Text(
                Countdown.format(left),
                style: context.text.titleLarge?.copyWith(
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _EntryCard extends StatelessWidget {
  const _EntryCard(this.drop, this.entry);

  final Drop drop;
  final DropEntry entry;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Row(
      spacing: Gap.md,
      children: [
        Icon(Icons.confirmation_number_outlined, color: context.colors.primary),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Your ticket, ${context.sizes.format(entry.size)}',
                style: context.text.titleSmall,
              ),
              Text(
                'Entered ${Fmt.weekday(entry.enteredAt)}',
                style: context.text.bodySmall,
              ),
            ],
          ),
        ),
        EntryPill(entry.statusAt(drop, DateTime.now())),
      ],
    ),
  );
}
