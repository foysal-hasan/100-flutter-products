import 'package:keysafe/core/core.dart';

import '../../domain/access_event.dart';
import '../../domain/item.dart';
import '../widgets/vault_widgets.dart';
import 'item_page.dart';

/// Who opened what, and when. Lists names, never secrets.
class ActivityPage extends StatefulWidget {
  const ActivityPage({super.key});

  @override
  State<ActivityPage> createState() => _ActivityPageState();
}

class _ActivityPageState extends State<ActivityPage> {
  bool? _changes;

  static IconData _icon(AccessAction action) => switch (action) {
    AccessAction.created => Icons.add_rounded,
    AccessAction.edited => Icons.edit_rounded,
    AccessAction.revealed => Icons.visibility_rounded,
    AccessAction.copied => Icons.copy_rounded,
    AccessAction.trashed || AccessAction.deleted => Icons.delete_rounded,
    AccessAction.restored => Icons.restore_from_trash_rounded,
    AccessAction.imported => Icons.download_rounded,
  };

  static String _dayLabel(DateTime day) {
    final now = DateTime.now();
    if (day.isSameDay(now)) return 'Today';
    if (day.isSameDay(DateTime(now.year, now.month, now.day - 1))) {
      return 'Yesterday';
    }
    return Fmt.weekday(day);
  }

  @override
  Widget build(BuildContext context) {
    final vault = context.watch<CollectionCubit<VaultItem>>();
    return Scaffold(
      appBar: AppBar(title: const Text('Activity')),
      body: CollectionView<AccessEvent>(
        empty: const EmptyState(
          icon: Icons.history_rounded,
          title: 'Nothing yet',
          message: 'Copies, views and changes are listed here.',
        ),
        builder: (context, all) {
          final events =
              all
                  .where(
                    (e) => _changes == null || e.action.isChange == _changes,
                  )
                  .toList()
                ..sort((a, b) => b.at.compareTo(a.at));
          return Column(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: ChoiceChips<bool?>(
                  values: const [null, false, true],
                  selected: _changes,
                  labelOf: (v) => switch (v) {
                    null => 'All',
                    false => 'Views and copies',
                    true => 'Changes',
                  },
                  onSelected: (v) => setState(() => _changes = v),
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                ),
              ),
              Expanded(
                child: events.isEmpty
                    ? EmptyState(
                        icon: Icons.filter_alt_off_outlined,
                        title: 'Nothing of this kind',
                        actionLabel: 'Clear filters',
                        onAction: () => setState(() => _changes = null),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                        itemCount: events.length,
                        itemBuilder: (context, i) {
                          final event = events[i];
                          final startsDay =
                              i == 0 || !events[i - 1].at.isSameDay(event.at);
                          final id = event.itemId;
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (startsDay)
                                Padding(
                                  padding: const EdgeInsets.only(
                                    top: 14,
                                    bottom: 4,
                                  ),
                                  child: Text(
                                    _dayLabel(event.at),
                                    style: context.text.titleSmall?.copyWith(
                                      color: context.colors.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: IconBadge(
                                  _icon(event.action),
                                  size: 40,
                                ),
                                title: Text(event.title),
                                subtitle: Text(
                                  [
                                    event.action.label,
                                    if (event.detail.isNotEmpty)
                                      event.detail.toLowerCase(),
                                  ].join(': '),
                                ),
                                trailing: Text(
                                  Fmt.time(event.at),
                                  style: context.text.bodySmall,
                                ),
                                onTap: id == null || vault.byId(id) == null
                                    ? null
                                    : () =>
                                          context.push<void>(ItemPage(id: id)),
                              ),
                            ],
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
