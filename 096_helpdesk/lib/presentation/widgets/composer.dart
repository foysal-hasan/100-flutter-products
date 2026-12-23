import 'package:helpdesk/core/core.dart';

import '../../domain/library.dart';
import '../../domain/people.dart';
import '../../domain/ticket.dart';
import '../../domain/ticket_actions.dart';
import '../desk.dart';
import 'macro_sheet.dart';

/// Reply box with three modes: public reply, internal note, and logging what
/// the customer said on another channel.
class Composer extends StatefulWidget {
  const Composer(this.ticket, {super.key});

  final Ticket ticket;

  @override
  State<Composer> createState() => _ComposerState();
}

class _ComposerState extends State<Composer> {
  final _text = TextEditingController();
  MessageKind _kind = MessageKind.reply;
  TicketStatus? _macroStatus;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _insertMacro() async {
    final macro = await context.sheet<Macro>((_) => MacroSheet(widget.ticket));
    if (macro == null || !mounted) return;
    final desk = Desk.read(context);
    context.read<CollectionCubit<Macro>>().update(macro.used());
    setState(() {
      _kind = MessageKind.reply;
      _macroStatus = macro.statusAfter;
      _text.text = macro.render(
        customer: desk.customerName(widget.ticket.customerId),
        ticket: widget.ticket.id,
        agent: desk.agentName(meId),
      );
    });
  }

  void _send() {
    final body = _text.text.trim();
    if (body.isEmpty) return;
    final desk = Desk.read(context);
    final now = DateTime.now();
    final signature = desk.prefs.signature.trim();
    final signed = _kind == MessageKind.reply && signature.isNotEmpty
        ? '$body\n\n$signature'
        : body;
    var ticket = widget.ticket;
    if (_kind == MessageKind.reply && ticket.isUnassigned) {
      ticket = ticket.assignTo(meId, desk.agentName(meId), meId, now);
    }
    context.read<CollectionCubit<Ticket>>().update(
      ticket.post(
        signed,
        _kind,
        _kind == MessageKind.customer ? ticket.customerId : meId,
        now,
        statusAfter: _macroStatus ?? desk.prefs.statusAfterReply,
      ),
    );
    setState(() {
      _text.clear();
      _macroStatus = null;
    });
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final desk = Desk.watch(context);
    final after = _macroStatus ?? desk.prefs.statusAfterReply;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.colors.surfaceContainerLow,
        border: Border(top: BorderSide(color: context.colors.outlineVariant)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  for (final (kind, label) in const [
                    (MessageKind.reply, 'Reply'),
                    (MessageKind.note, 'Note'),
                    (MessageKind.customer, 'Log customer'),
                  ])
                    _ModeTab(
                      label: label,
                      active: _kind == kind,
                      onTap: () => setState(() => _kind = kind),
                    ),
                  const Spacer(),
                  IconButton(
                    tooltip: 'Insert macro',
                    onPressed: _insertMacro,
                    icon: const Icon(Icons.bolt_rounded),
                  ),
                ],
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                spacing: Gap.sm,
                children: [
                  Expanded(
                    child: TextField(
                      key: const ValueKey('composer'),
                      controller: _text,
                      minLines: 1,
                      maxLines: 5,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        hintText: switch (_kind) {
                          MessageKind.reply =>
                            'Reply, then set to ${after.label}',
                          MessageKind.note => 'Only your team sees this',
                          MessageKind.customer => 'What the customer said',
                        },
                      ),
                    ),
                  ),
                  IconButton.filled(
                    tooltip: 'Send',
                    onPressed: _send,
                    icon: Icon(
                      _kind == MessageKind.reply
                          ? Icons.send_rounded
                          : Icons.check_rounded,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModeTab extends StatelessWidget {
  const _ModeTab({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(8),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      child: Text(
        label,
        style: context.text.labelLarge?.copyWith(
          color: active
              ? context.colors.primary
              : context.colors.onSurfaceVariant,
        ),
      ),
    ),
  );
}
