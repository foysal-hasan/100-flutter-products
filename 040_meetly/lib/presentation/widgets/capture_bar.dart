import 'package:meetly/core/core.dart';

import '../../domain/meeting.dart';
import '../meeting_context.dart';
import 'action_sheet.dart';
import 'decision_sheet.dart';

/// Records results without leaving the running meeting.
class CaptureBar extends StatelessWidget {
  const CaptureBar({super.key, required this.meeting});

  final Meeting meeting;

  Future<void> _park(BuildContext context) async {
    final text = await context.sheet<String>((_) => const _ParkSheet());
    if (text == null || !context.mounted) return;
    final cubit = context.meetingsCubit;
    final current = cubit.byId(meeting.id);
    if (current == null || current.parked.contains(text)) return;
    await cubit.update(current.copyWith(parked: [...current.parked, text]));
  }

  @override
  Widget build(BuildContext context) => Material(
    color: context.colors.surfaceContainerLow,
    child: DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: context.colors.outlineVariant)),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 6),
          child: Row(
            children: [
              for (final (icon, label, count, action) in [
                (
                  Icons.gavel_rounded,
                  'Decision',
                  meeting.decisions.length,
                  () => editDecision(context, meeting),
                ),
                (
                  Icons.task_alt_rounded,
                  'Action',
                  meeting.actions.length,
                  () => editAction(context, meeting),
                ),
                (
                  Icons.local_parking_rounded,
                  'Park',
                  meeting.parked.length,
                  () => _park(context),
                ),
              ])
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: action,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Badge.count(
                            count: count,
                            isLabelVisible: count > 0,
                            backgroundColor: context.colors.primary,
                            child: Icon(icon, color: context.colors.primary),
                          ),
                          const SizedBox(height: 4),
                          Text(label, style: context.text.labelMedium),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _ParkSheet extends StatefulWidget {
  const _ParkSheet();

  @override
  State<_ParkSheet> createState() => _ParkSheetState();
}

class _ParkSheetState extends State<_ParkSheet> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text('Park a topic', style: context.text.titleLarge),
      const SizedBox(height: 4),
      Text(
        'Good point, wrong moment. It joins the next agenda.',
        style: context.text.bodyMedium?.copyWith(
          color: context.colors.onSurfaceVariant,
        ),
      ),
      const SizedBox(height: 14),
      TextField(
        key: const ValueKey('park_text'),
        controller: _text,
        textCapitalization: TextCapitalization.sentences,
        onChanged: (_) => setState(() {}),
        decoration: const InputDecoration(hintText: 'Topic'),
      ),
      const SizedBox(height: 16),
      FilledButton(
        onPressed: _text.text.trim().isEmpty
            ? null
            : () => context.pop(_text.text.trim()),
        child: const Text('Park it'),
      ),
    ],
  );
}
