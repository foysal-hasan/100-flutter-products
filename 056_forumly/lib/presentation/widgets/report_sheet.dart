import 'package:forumly/core/core.dart';

import '../../domain/moderation.dart';
import '../forum_actions.dart';
import '../forum_scope.dart';

/// Asks for a reason and files a report.
Future<void> showReportSheet(
  BuildContext context, {
  required ReportTarget target,
  required String targetId,
  String? communityId,
}) => context.sheet<void>(
  (_) => _ReportForm(
    target: target,
    onSubmit: (reason, note) => context.fileReport(
      Report(
        id: newId(),
        target: target,
        targetId: targetId,
        communityId: communityId,
        reporterId: context.meId,
        reason: reason,
        note: note,
        createdAt: DateTime.now(),
      ),
    ),
  ),
);

class _ReportForm extends StatefulWidget {
  const _ReportForm({required this.target, required this.onSubmit});

  final ReportTarget target;
  final void Function(ReportReason reason, String note) onSubmit;

  @override
  State<_ReportForm> createState() => _ReportFormState();
}

class _ReportFormState extends State<_ReportForm> {
  final _note = TextEditingController();
  ReportReason? _reason;

  bool get _needsNote =>
      _reason == ReportReason.other && _note.text.trim().isEmpty;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _submit() {
    context.pop<void>();
    widget.onSubmit(_reason!, _note.text.trim());
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('Report this ${widget.target.name}', style: context.text.titleLarge),
      const SizedBox(height: Gap.xs),
      Text(
        'Only moderators see your report. The post is hidden for you right away.',
        style: context.text.bodyMedium?.copyWith(
          color: context.colors.onSurfaceVariant,
        ),
      ),
      const SizedBox(height: Gap.md),
      RadioGroup<ReportReason>(
        groupValue: _reason,
        onChanged: (reason) => setState(() => _reason = reason),
        child: Column(
          children: [
            for (final reason in ReportReason.values)
              RadioListTile<ReportReason>(
                contentPadding: EdgeInsets.zero,
                dense: true,
                value: reason,
                title: Text(reason.label, style: context.text.titleSmall),
                subtitle: Text(reason.hint),
              ),
          ],
        ),
      ),
      const SizedBox(height: Gap.sm),
      TextField(
        controller: _note,
        maxLength: 200,
        minLines: 1,
        maxLines: 3,
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration(
          labelText: _reason == ReportReason.other
              ? 'What is wrong?'
              : 'Details (optional)',
        ),
      ),
      const SizedBox(height: Gap.sm),
      SizedBox(
        width: double.infinity,
        child: FilledButton(
          onPressed: _reason == null || _needsNote ? null : _submit,
          child: const Text('Send report'),
        ),
      ),
    ],
  );
}
