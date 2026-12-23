import 'package:pipeline_crm/core/core.dart';

import '../../domain/activity.dart';
import '../cubits/preferences_cubit.dart';
import '../cubits/sales_desk.dart';
import '../pages/activity_form_page.dart';
import '../pages/deal_detail_page.dart';
import 'lookups.dart';

class ActivityTile extends StatelessWidget {
  const ActivityTile(this.activity, {super.key, this.showDeal = true});

  final Activity activity;
  final bool showDeal;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final overdue = activity.isOverdue(now);
    final deal = context.deal(activity.dealId);
    final canEdit = deal != null && context.access.canEdit(deal);
    final when = activity.due.isSameDay(now)
        ? Fmt.time(activity.due)
        : '${Fmt.weekday(activity.due)}, ${Fmt.time(activity.due)}';
    return ListTile(
      contentPadding: const EdgeInsets.fromLTRB(14, 2, 6, 2),
      onTap: () => context.sheet<void>((_) => ActivitySheet(activity.id)),
      leading: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: (overdue ? context.colors.error : context.colors.primary)
              .withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(
          activity.type.icon,
          size: 20,
          color: overdue ? context.colors.error : context.colors.primary,
        ),
      ),
      title: Text(
        activity.subject,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: context.text.titleSmall?.copyWith(
          decoration: activity.done ? TextDecoration.lineThrough : null,
          color: activity.done ? context.colors.onSurfaceVariant : null,
        ),
      ),
      subtitle: Text(
        [when, if (showDeal) ?deal?.title].join(' · '),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: context.text.bodySmall?.copyWith(
          color: overdue
              ? context.colors.error
              : context.colors.onSurfaceVariant,
        ),
      ),
      trailing: IconButton(
        tooltip: activity.done ? 'Completed' : 'Complete',
        onPressed: activity.done || !canEdit
            ? null
            : () => context.sheet<void>((_) => CompleteSheet(activity)),
        icon: Icon(
          activity.done
              ? Icons.check_circle_rounded
              : Icons.radio_button_unchecked_rounded,
          color: activity.done ? const Color(0xFF059669) : null,
        ),
      ),
    );
  }
}

class ActivitySheet extends StatelessWidget {
  const ActivitySheet(this.activityId, {super.key});

  final String activityId;

  @override
  Widget build(BuildContext context) {
    final activities = context.watch<CollectionCubit<Activity>>();
    final activity = activities.byId(activityId);
    if (activity == null) return const SizedBox(height: 80);
    final deal = context.deal(activity.dealId);
    final canEdit = deal != null && context.access.canEdit(deal);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(activity.subject, style: context.text.titleLarge),
        const SizedBox(height: 4),
        Text(
          '${activity.type.label} · ${Fmt.weekday(activity.due)}, ${Fmt.time(activity.due)} · ${context.memberName(activity.ownerId)}',
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        if (activity.outcome.isNotEmpty) ...[
          const SizedBox(height: 14),
          AppCard(child: Text(activity.outcome)),
        ],
        const SizedBox(height: 12),
        if (deal != null)
          ListTile(
            leading: const Icon(Icons.view_kanban_outlined),
            title: Text(deal.title),
            subtitle: Text(deal.stage.label),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => context
              ..pop<void>()
              ..push<void>(DealDetailPage(dealId: deal.id)),
          ),
        if (canEdit && !activity.done)
          ListTile(
            leading: const Icon(Icons.edit_calendar_outlined),
            title: const Text('Edit or reschedule'),
            onTap: () => context
              ..pop<void>()
              ..push<void>(
                ActivityFormPage(dealId: deal.id, activity: activity),
              ),
          ),
        if (canEdit && activity.done)
          ListTile(
            leading: const Icon(Icons.undo_rounded),
            title: const Text('Mark as not done'),
            onTap: () {
              activities.update(activity.reopen());
              context.pop<void>();
            },
          ),
        if (canEdit)
          ListTile(
            leading: const Icon(Icons.delete_outline_rounded),
            title: const Text('Delete activity'),
            textColor: context.colors.error,
            iconColor: context.colors.error,
            onTap: () {
              activities.remove(activity.id);
              context
                ..undoToast('Activity deleted', () => activities.add(activity))
                ..pop<void>();
            },
          ),
      ],
    );
  }
}

class CompleteSheet extends StatefulWidget {
  const CompleteSheet(this.activity, {super.key});

  final Activity activity;

  @override
  State<CompleteSheet> createState() => _CompleteSheetState();
}

class _CompleteSheetState extends State<CompleteSheet> {
  final _outcome = TextEditingController();

  @override
  void dispose() {
    _outcome.dispose();
    super.dispose();
  }

  void _save({required bool followUp}) {
    SalesDesk.of(context).completeActivity(widget.activity, _outcome.text);
    context.pop<void>();
    if (followUp) {
      context.push<void>(ActivityFormPage(dealId: widget.activity.dealId));
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 14,
    children: [
      Text('How did it go?', style: context.text.titleLarge),
      TextField(
        controller: _outcome,
        minLines: 3,
        maxLines: 5,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(
          hintText: 'Outcome of "${widget.activity.subject}" (optional)',
        ),
      ),
      FilledButton(
        onPressed: () => _save(followUp: true),
        child: const Text('Complete and plan next step'),
      ),
      OutlinedButton(
        onPressed: () => _save(followUp: false),
        child: const Text('Complete'),
      ),
    ],
  );
}
