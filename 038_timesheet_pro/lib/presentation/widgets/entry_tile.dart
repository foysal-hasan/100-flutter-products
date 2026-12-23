import 'package:timesheet_pro/core/core.dart';

import '../../domain/project.dart';
import '../../domain/time_entry.dart';
import '../../domain/week.dart';
import '../pages/entry_editor_page.dart';
import '../work_context.dart';

/// A logged entry. Shows a lock when it can no longer change.
class EntryTile extends StatelessWidget {
  const EntryTile({super.key, required this.entry, this.onContinue});

  final TimeEntry entry;

  /// Restarts the same work; hidden when null.
  final VoidCallback? onContinue;

  @override
  Widget build(BuildContext context) {
    final project = context.find<Project>(entry.projectId);
    final locked = lockReason(entry, context.all<WeekSubmission>());
    final muted = context.text.bodySmall?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    final title = entry.note.isNotEmpty
        ? entry.note
        : entry.task.isNotEmpty
        ? entry.task
        : project?.name ?? 'Removed project';
    return InkWell(
      onTap: () => context.push<void>(EntryEditorPage(entry: entry)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 11, 6, 11),
        child: Row(
          children: [
            Container(
              width: 4,
              height: 36,
              decoration: BoxDecoration(
                color: Color(project?.color ?? 0xFF64748B),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleSmall,
                  ),
                  Text(
                    [
                      project?.name ?? 'Removed project',
                      if (entry.task.isNotEmpty && title != entry.task)
                        entry.task,
                    ].join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: muted,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              spacing: 2,
              children: [
                Text(
                  formatHours(entry.duration),
                  style: context.text.titleSmall?.copyWith(
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                Text(
                  '${Fmt.time(entry.start)}–${Fmt.time(entry.end)}',
                  style: muted,
                ),
              ],
            ),
            SizedBox(
              width: 44,
              child: onContinue != null
                  ? IconButton(
                      tooltip: 'Continue $title',
                      onPressed: onContinue,
                      icon: Icon(
                        Icons.play_arrow_rounded,
                        color: context.colors.primary,
                      ),
                    )
                  : Icon(
                      locked != null
                          ? Icons.lock_outline_rounded
                          : Icons.chevron_right_rounded,
                      size: locked != null ? 16 : 20,
                      semanticLabel: locked,
                      color: context.colors.onSurfaceVariant,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Card with a divider between [children].
class ListCard extends StatelessWidget {
  const ListCard({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Card(
    child: Column(
      children: [
        for (final (i, child) in children.indexed) ...[
          if (i > 0) const Divider(indent: 16),
          child,
        ],
      ],
    ),
  );
}
