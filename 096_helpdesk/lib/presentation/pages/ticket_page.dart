import 'package:helpdesk/core/core.dart';

import '../../domain/library.dart';
import '../../domain/people.dart';
import '../../domain/ticket.dart';
import '../../domain/ticket_actions.dart';
import '../desk.dart';
import '../widgets/composer.dart';
import '../widgets/message_bubble.dart';
import '../widgets/ticket_header.dart';
import 'article_page.dart';
import 'history_page.dart';
import 'merge_page.dart';
import 'ticket_form_page.dart';

enum _Menu { edit, history, merge, delete }

class TicketPage extends StatelessWidget {
  const TicketPage({super.key, required this.id});

  final String id;

  Future<void> _onMenu(BuildContext context, _Menu item, Ticket ticket) async {
    switch (item) {
      case _Menu.edit:
        await context.push<void>(TicketFormPage(ticket: ticket));
      case _Menu.history:
        await context.push<void>(HistoryPage(ticketId: id));
      case _Menu.merge:
        final target = await context.push<String>(MergePage(ticket: ticket));
        if (target != null && context.mounted) {
          await Navigator.of(context).pushReplacement<void, void>(
            MaterialPageRoute(builder: (_) => TicketPage(id: target)),
          );
        }
      case _Menu.delete:
        final sure = await context.confirm(
          title: 'Delete #${ticket.id}?',
          message: 'The conversation and its history are removed.',
          action: 'Delete',
        );
        if (sure && context.mounted) {
          context
            ..removeWithUndo<Ticket>(ticket, 'Ticket #${ticket.id} deleted')
            ..pop<void>();
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    final desk = Desk.watch(context);
    final ticket = context.watch<CollectionCubit<Ticket>>().byId(id);
    if (ticket == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.search_off_rounded,
          title: 'Ticket not found',
          message: 'It may have been deleted.',
        ),
      );
    }
    final related = relatedArticles(
      ticket.subject,
      context.watch<CollectionCubit<Article>>().items,
    ).take(2);
    return Scaffold(
      appBar: AppBar(
        title: Text('#${ticket.id}'),
        actions: [
          if (!ticket.isMerged)
            IconButton(
              tooltip: ticket.isSolved ? 'Reopen' : 'Solve',
              onPressed: () => context.saveTickets(
                [
                  ticket.changeStatus(
                    ticket.isSolved ? TicketStatus.open : TicketStatus.solved,
                    meId,
                    DateTime.now(),
                  ),
                ],
                ticket.isSolved ? 'Ticket reopened' : 'Ticket solved',
                previous: [ticket],
              ),
              icon: Icon(
                ticket.isSolved
                    ? Icons.replay_rounded
                    : Icons.check_circle_outline_rounded,
              ),
            ),
          PopupMenuButton<_Menu>(
            tooltip: 'More',
            onSelected: (item) => _onMenu(context, item, ticket),
            itemBuilder: (_) => [
              PopupMenuItem(
                value: _Menu.edit,
                enabled: !ticket.isMerged,
                child: const Text('Edit details'),
              ),
              const PopupMenuItem(
                value: _Menu.history,
                child: Text('Audit trail'),
              ),
              PopupMenuItem(
                value: _Menu.merge,
                enabled: desk.can(Permission.mergeTickets) && !ticket.isMerged,
                child: const Text('Merge into another'),
              ),
              PopupMenuItem(
                value: _Menu.delete,
                enabled: desk.can(Permission.deleteTickets),
                child: const Text('Delete'),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              children: [
                TicketHeader(ticket),
                const SizedBox(height: Gap.lg),
                for (final m in ticket.messages) MessageBubble(m),
                if (ticket.isSolved && !ticket.isMerged) RatingCard(ticket),
                if (!ticket.isSolved && related.isNotEmpty) ...[
                  const SectionHeader('Suggested articles'),
                  for (final a in related)
                    Padding(
                      padding: const EdgeInsets.only(bottom: Gap.sm),
                      child: AppCard(
                        padding: const EdgeInsets.all(14),
                        onTap: () => context.push<void>(ArticlePage(id: a.id)),
                        child: Row(
                          spacing: 10,
                          children: [
                            Icon(
                              Icons.menu_book_outlined,
                              size: 20,
                              color: context.colors.primary,
                            ),
                            Expanded(
                              child: Text(
                                a.title,
                                style: context.text.titleSmall,
                              ),
                            ),
                            const Icon(Icons.chevron_right_rounded, size: 20),
                          ],
                        ),
                      ),
                    ),
                ],
              ],
            ),
          ),
          if (ticket.isMerged)
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () =>
                        context.push<void>(TicketPage(id: ticket.mergedInto)),
                    child: Text('Continue in #${ticket.mergedInto}'),
                  ),
                ),
              ),
            )
          else
            Composer(ticket),
        ],
      ),
    );
  }
}
