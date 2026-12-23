import 'package:helpdesk/core/core.dart';

import '../../domain/library.dart';
import '../../domain/ticket.dart';
import 'tone.dart';

/// Picks a macro for [ticket]; those for its topic come first.
class MacroSheet extends StatelessWidget {
  const MacroSheet(this.ticket, {super.key});

  final Ticket ticket;

  @override
  Widget build(BuildContext context) {
    int rank(Macro m) => m.topic == ticket.topic
        ? 0
        : m.topic == null
        ? 1
        : 2;
    final macros = [...context.watch<CollectionCubit<Macro>>().items]
      ..sort((a, b) {
        final byTopic = rank(a).compareTo(rank(b));
        return byTopic != 0 ? byTopic : b.uses.compareTo(a.uses);
      });
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Insert a macro', style: context.text.titleLarge),
        const SizedBox(height: Gap.xs),
        Text(
          'You can edit the text before sending.',
          style: context.text.bodySmall,
        ),
        const SizedBox(height: Gap.sm),
        if (macros.isEmpty)
          const EmptyState(
            icon: Icons.bolt_rounded,
            title: 'No macros yet',
            message: 'Create one in the Library tab.',
          ),
        for (final m in macros)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(m.title),
            subtitle: Text(
              m.body.replaceAll('\n', ' '),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: m.statusAfter == null
                ? null
                : Pill(
                    m.statusAfter!.label,
                    color: context.tone(m.statusAfter!.color),
                  ),
            onTap: () => context.pop(m),
          ),
      ],
    );
  }
}
