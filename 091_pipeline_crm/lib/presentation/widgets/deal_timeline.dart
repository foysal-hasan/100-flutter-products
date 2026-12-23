import 'package:pipeline_crm/core/core.dart';

import '../../domain/activity.dart';
import '../../domain/audit.dart';
import '../../domain/deal.dart';
import '../../domain/timeline.dart';
import '../cubits/preferences_cubit.dart';
import '../cubits/sales_desk.dart';

class DealTimeline extends StatefulWidget {
  const DealTimeline(this.deal, {super.key});

  final Deal deal;

  @override
  State<DealTimeline> createState() => _DealTimelineState();
}

class _DealTimelineState extends State<DealTimeline> {
  final _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _add() {
    if (_note.text.trim().isEmpty) return;
    SalesDesk.of(context).addNote(widget.deal, _note.text);
    _note.clear();
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final events = dealTimeline(
      widget.deal.id,
      notes: context.watch<CollectionCubit<Note>>().items,
      activities: context.watch<CollectionCubit<Activity>>().items,
      audit: context.watch<CollectionCubit<AuditEntry>>().items,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 16),
        if (context.access.canEdit(widget.deal))
          TextField(
            controller: _note,
            minLines: 1,
            maxLines: 4,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              hintText: 'Add a note',
              suffixIcon: IconButton(
                tooltip: 'Save note',
                onPressed: _add,
                icon: Icon(Icons.send_rounded, color: context.colors.primary),
              ),
            ),
          ),
        const SizedBox(height: 20),
        if (events.isEmpty)
          const EmptyState(
            icon: Icons.history_rounded,
            title: 'No history yet',
          ),
        for (final (i, event) in events.indexed)
          _EventRow(event, isLast: i == events.length - 1),
      ],
    );
  }
}

class _EventRow extends StatelessWidget {
  const _EventRow(this.event, {required this.isLast});

  final TimelineEvent event;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final tone = event.isNote
        ? context.colors.tertiary
        : context.colors.primary;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Column(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: tone.withValues(alpha: 0.13),
                  shape: BoxShape.circle,
                ),
                child: Icon(event.icon, size: 18, color: tone),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    color: context.colors.outlineVariant,
                  ),
                ),
            ],
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 20, top: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(event.title, style: context.text.titleSmall),
                  Text(
                    '${Fmt.weekday(event.at)}, ${Fmt.time(event.at)}',
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                  if (event.body.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    if (event.isNote)
                      AppCard(
                        padding: const EdgeInsets.all(12),
                        child: Text(event.body, style: context.text.bodyMedium),
                      )
                    else
                      Text(event.body, style: context.text.bodyMedium),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
