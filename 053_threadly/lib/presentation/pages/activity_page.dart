import 'package:threadly/core/core.dart';

import '../../domain/activity.dart';
import '../../domain/writer.dart';
import '../cubits/notes_cubit.dart';
import '../cubits/reading_cubit.dart';
import '../widgets/lookups.dart';
import '../widgets/writer_tile.dart';
import 'thread_page.dart';
import 'writer_page.dart';

/// Everything newer counts as unread. Before the first visit that is one day.
DateTime _seenAt(ReadingPrefs prefs) =>
    prefs.activitySeenAt ?? DateTime.now().subtract(const Duration(days: 1));

List<ActivityItem> _activity(BuildContext context) {
  final writers = context.watch<WritersCubit>();
  return buildActivity(
    notes: context.watch<NotesCubit>().items,
    writers: writers.items,
    handle: writers.byId(me)?.handle ?? '',
    rules: context.watchRules(),
  );
}

/// Badge count of the activity tab.
int unseenActivity(BuildContext context) {
  final seen = _seenAt(context.watch<ReadingCubit>().state);
  return _activity(context).where((i) => i.at.isAfter(seen)).length;
}

enum _Filter {
  all('All'),
  conversation('Replies'),
  reactions('Reactions'),
  followers('Followers');

  const _Filter(this.label);

  final String label;

  bool accepts(ActivityKind kind) => switch (this) {
    _Filter.all => true,
    _Filter.conversation =>
      kind == ActivityKind.reply ||
          kind == ActivityKind.mention ||
          kind == ActivityKind.quote,
    _Filter.reactions =>
      kind == ActivityKind.like || kind == ActivityKind.repost,
    _Filter.followers => kind == ActivityKind.follow,
  };
}

class ActivityPage extends StatefulWidget {
  const ActivityPage({super.key});

  @override
  State<ActivityPage> createState() => _ActivityPageState();
}

class _ActivityPageState extends State<ActivityPage> {
  var _filter = _Filter.all;

  @override
  Widget build(BuildContext context) {
    final all = _activity(context);
    final items = all.where((i) => _filter.accepts(i.kind)).toList();
    final cubit = context.watch<ReadingCubit>();
    final seen = _seenAt(cubit.state);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Activity'),
        actions: [
          TextButton(
            onPressed: all.any((i) => i.at.isAfter(seen))
                ? cubit.markActivitySeen
                : null,
            child: const Text('Mark all read'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        children: [
          ChoiceChips<_Filter>(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            values: _Filter.values,
            selected: _filter,
            labelOf: (f) => f.label,
            onSelected: (f) => setState(() => _filter = f),
          ),
          const Divider(),
          if (items.isEmpty)
            EmptyState(
              icon: Icons.notifications_none_rounded,
              title: 'Nothing here yet',
              actionLabel: _filter == _Filter.all ? null : 'Show everything',
              onAction: () => setState(() => _filter = _Filter.all),
            ),
          for (final item in items)
            _ActivityTile(item, isNew: item.at.isAfter(seen)),
        ],
      ),
    );
  }
}

class _ActivityTile extends StatelessWidget {
  const _ActivityTile(this.item, {required this.isNew});

  final ActivityItem item;
  final bool isNew;

  @override
  Widget build(BuildContext context) {
    final actor = item.actorIds.first;
    final others = item.actorIds.length - 1;
    final writer = context.writerOf(actor);
    final (icon, color, verb) = switch (item.kind) {
      ActivityKind.like => (
        Icons.favorite_rounded,
        context.colors.tertiary,
        'liked your note',
      ),
      ActivityKind.repost => (
        Icons.repeat_rounded,
        const Color(0xFF0D9488),
        'reposted your note',
      ),
      ActivityKind.reply => (
        Icons.chat_bubble_rounded,
        const Color(0xFF2563EB),
        'replied to you',
      ),
      ActivityKind.mention => (
        Icons.alternate_email_rounded,
        const Color(0xFF7C3AED),
        'mentioned you',
      ),
      ActivityKind.quote => (
        Icons.format_quote_rounded,
        const Color(0xFFD97706),
        'quoted you',
      ),
      ActivityKind.follow => (
        Icons.person_add_rounded,
        context.colors.onSurface,
        'followed you',
      ),
    };
    final note = item.note;
    return InkWell(
      onTap: () => context.push<void>(
        note == null ? WriterPage(id: actor) : ThreadPage(id: note.id),
      ),
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        decoration: BoxDecoration(
          color: isNew
              ? context.colors.tertiary.withValues(alpha: 0.045)
              : null,
          border: Border(
            bottom: BorderSide(color: context.colors.outlineVariant),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 7),
              child: Icon(icon, size: 21, color: color),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      for (final id in item.actorIds.take(5))
                        Padding(
                          padding: const EdgeInsets.only(right: 5),
                          child: Avatar(context.nameOf(id), size: 34),
                        ),
                      const Spacer(),
                      Text(
                        shortAge(item.at),
                        style: context.text.bodySmall?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: context.nameOf(actor),
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        TextSpan(
                          text: others == 0
                              ? ' $verb'
                              : ' and $others '
                                    '${others == 1 ? 'other' : 'others'} $verb',
                        ),
                      ],
                    ),
                    style: context.text.bodyLarge,
                  ),
                  if (note != null)
                    Text(
                      note.body,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.bodyMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    )
                  else if (writer != null && !writer.isFollowed)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: FollowButton(writer),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
