import 'package:meetcircle/core/core.dart';

import '../../domain/safety.dart';
import 'safety_cubit.dart';

/// Reports a person or a piece of content, optionally blocking its author.
class ReportPage extends StatefulWidget {
  const ReportPage({
    super.key,
    required this.targetId,
    required this.targetName,
    this.quote,
    this.blockId,
    this.blockName,
  });

  final String targetId;
  final String targetName;

  /// Excerpt of the reported content.
  final String? quote;

  /// Person offered for blocking together with the report.
  final String? blockId;
  final String? blockName;

  @override
  State<ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends State<ReportPage> {
  final _note = TextEditingController();
  ReportReason? _reason;
  String? _error;
  bool _alsoBlock = false;
  bool _justSent = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final error = validateReport(_reason, _note.text);
    setState(() => _error = error);
    if (error != null) return;
    final cubit = context.read<SafetyCubit>();
    setState(() => _justSent = true);
    await cubit.report(
      widget.targetId,
      widget.targetName,
      _reason!,
      _note.text,
    );
    if (_alsoBlock && widget.blockId != null) {
      await cubit.block(widget.blockId!, widget.blockName ?? widget.targetName);
    }
  }

  @override
  Widget build(BuildContext context) {
    final report = context.watch<SafetyCubit>().reportOn(widget.targetId);
    return Scaffold(
      appBar: AppBar(title: const Text('Report')),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: FilledButton(
            onPressed: report == null ? _submit : () => context.pop(),
            child: Text(report == null ? 'Send report' : 'Done'),
          ),
        ),
      ),
      body: report == null
          ? ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              children: [
                Text(
                  'Why are you reporting this?',
                  style: context.text.headlineSmall,
                ),
                const SizedBox(height: 6),
                Text(
                  '${widget.targetName}. Reports are private: nobody is told who sent '
                  'them.',
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                if (widget.quote case final quote?) ...[
                  const SizedBox(height: 14),
                  AppCard(
                    child: Text(
                      quote,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.bodyMedium,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                for (final reason in ReportReason.values)
                  _ReasonTile(
                    reason: reason,
                    selected: _reason == reason,
                    onTap: () => setState(() {
                      _reason = reason;
                      _error = null;
                    }),
                  ),
                const SizedBox(height: 12),
                TextField(
                  controller: _note,
                  minLines: 2,
                  maxLines: 5,
                  maxLength: 400,
                  decoration: InputDecoration(
                    labelText: _reason == ReportReason.other
                        ? 'What happened?'
                        : 'Details (optional)',
                    alignLabelWithHint: true,
                    errorText: _error,
                  ),
                ),
                if (widget.blockId != null)
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text('Also block ${widget.blockName}'),
                    value: _alsoBlock,
                    onChanged: (on) => setState(() => _alsoBlock = on),
                  ),
              ],
            )
          : EmptyState(
              icon: Icons.verified_user_outlined,
              title: _justSent ? 'Report sent' : 'Already reported',
              message:
                  '${report.reason!.label}, sent ${Fmt.ago(report.createdAt)}.\n'
                  'Reference ${report.reference}. You can find or withdraw it '
                  'in Safety.',
            ),
    );
  }
}

class _ReasonTile extends StatelessWidget {
  const _ReasonTile({
    required this.reason,
    required this.selected,
    required this.onTap,
  });

  final ReportReason reason;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    button: true,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(reason.label, style: context.text.titleSmall),
                  const SizedBox(height: 2),
                  Text(
                    reason.detail,
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Icon(
              selected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
              color: selected ? context.colors.primary : context.colors.outline,
            ),
          ],
        ),
      ),
    ),
  );
}
