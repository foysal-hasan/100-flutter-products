import 'package:solemate/core/core.dart';

import '../../domain/bookmark.dart';
import '../../domain/drop.dart';
import '../cubits/preferences_cubit.dart';
import '../widgets/drop_card.dart';
import '../widgets/inbox_button.dart';

enum _View { upcoming, entries, past }

/// Release calendar, the shopper's draw entries and past drops.
class DropsPage extends StatefulWidget {
  const DropsPage({super.key});

  @override
  State<DropsPage> createState() => _DropsPageState();
}

class _DropsPageState extends State<DropsPage> {
  _View _view = _View.upcoming;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      titleSpacing: 20,
      title: const Text('Drops'),
      actions: const [InboxButton(), SizedBox(width: 10)],
    ),
    body: Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
          child: SizedBox(
            width: double.infinity,
            child: SegmentedButton<_View>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: _View.upcoming, label: Text('Calendar')),
                ButtonSegment(value: _View.entries, label: Text('My entries')),
                ButtonSegment(value: _View.past, label: Text('Past')),
              ],
              selected: {_view},
              onSelectionChanged: (views) =>
                  setState(() => _view = views.first),
            ),
          ),
        ),
        Expanded(
          child: CollectionView<Drop>(
            builder: (context, drops) => switch (_view) {
              _View.upcoming => _Calendar(drops),
              _View.entries => _Entries(drops),
              _View.past => _Past(drops),
            },
          ),
        ),
      ],
    ),
  );
}

class _Calendar extends StatelessWidget {
  const _Calendar(this.drops);

  final List<Drop> drops;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final open = drops.where((d) => d.phaseAt(now) == DropPhase.open).toList()
      ..sort((a, b) => a.closesAt.compareTo(b.closesAt));
    final upcoming =
        drops.where((d) => d.phaseAt(now) == DropPhase.upcoming).toList()
          ..sort((a, b) => a.opensAt.compareTo(b.opensAt));
    if (open.isEmpty && upcoming.isEmpty) {
      return const EmptyState(
        icon: Icons.event_outlined,
        title: 'Nothing scheduled',
        message: 'New drops are announced here first.',
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      children: [
        for (final (title, items) in [
          ('Open now', open),
          ('Coming up', upcoming),
        ])
          if (items.isNotEmpty) ...[
            SectionHeader(
              title,
              padding: const EdgeInsets.only(top: Gap.md, bottom: Gap.md),
            ),
            for (final drop in items)
              Padding(
                padding: const EdgeInsets.only(bottom: Gap.md),
                child: DropTile(
                  drop,
                  trailing: drop.phaseAt(now) == DropPhase.upcoming
                      ? ReminderButton(drop)
                      : const Icon(Icons.chevron_right_rounded),
                ),
              ),
          ],
      ],
    );
  }
}

class _Entries extends StatelessWidget {
  const _Entries(this.drops);

  final List<Drop> drops;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final entries = context.watch<CollectionCubit<DropEntry>>().items;
    if (entries.isEmpty) {
      return const EmptyState(
        icon: Icons.confirmation_number_outlined,
        title: 'No entries yet',
        message: 'Entering a draw is free. You pay only if you win.',
      );
    }
    final byId = {for (final drop in drops) drop.id: drop};
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        for (final entry in entries)
          if (byId[entry.id] case final drop?)
            Padding(
              padding: const EdgeInsets.only(bottom: Gap.md),
              child: DropTile(
                drop,
                trailing: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  spacing: 6,
                  children: [
                    EntryPill(entry.statusAt(drop, now)),
                    Text(
                      context.sizes.format(entry.size),
                      style: context.text.labelMedium,
                    ),
                  ],
                ),
              ),
            ),
      ],
    );
  }
}

class _Past extends StatelessWidget {
  const _Past(this.drops);

  final List<Drop> drops;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final past = drops.where((d) => d.phaseAt(now) == DropPhase.closed).toList()
      ..sort((a, b) => b.closesAt.compareTo(a.closesAt));
    if (past.isEmpty) {
      return const EmptyState(
        icon: Icons.history_rounded,
        title: 'No past drops',
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        for (final drop in past)
          Padding(
            padding: const EdgeInsets.only(bottom: Gap.md),
            child: DropTile(
              drop,
              trailing: const Icon(Icons.chevron_right_rounded),
            ),
          ),
      ],
    );
  }
}

class EntryPill extends StatelessWidget {
  const EntryPill(this.status, {super.key});

  final EntryStatus status;

  @override
  Widget build(BuildContext context) => Pill(
    status.label,
    color: switch (status) {
      EntryStatus.won || EntryStatus.purchased => const Color(0xFF1E9E63),
      EntryStatus.pending => context.colors.primary,
      _ => context.colors.onSurfaceVariant,
    },
  );
}

class ReminderButton extends StatelessWidget {
  const ReminderButton(this.drop, {super.key});

  final Drop drop;

  Future<void> _toggle(BuildContext context, {required bool isOn}) async {
    final reminders = context.read<CollectionCubit<DropReminder>>();
    final isDone = isOn
        ? await reminders.remove(drop.id)
        : await reminders.add(DropReminder(drop.id));
    if (!context.mounted || !isDone) return;
    context.toast(
      isOn
          ? 'Reminder removed'
          : 'Your inbox will tell you when this drop opens',
    );
  }

  @override
  Widget build(BuildContext context) {
    final isOn =
        context.watch<CollectionCubit<DropReminder>>().byId(drop.id) != null;
    return IconButton(
      tooltip: isOn ? 'Remove reminder' : 'Remind me',
      onPressed: () => _toggle(context, isOn: isOn),
      icon: Icon(
        isOn
            ? Icons.notifications_active_rounded
            : Icons.notification_add_outlined,
        color: isOn ? context.colors.primary : null,
      ),
    );
  }
}
