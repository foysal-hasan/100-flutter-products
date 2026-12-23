import 'package:pipeline_crm/core/core.dart';

import '../../domain/deal.dart';
import '../../domain/team.dart';
import '../cubits/preferences_cubit.dart';
import '../cubits/sales_desk.dart';
import '../widgets/close_deal_sheet.dart';
import '../widgets/deal_header.dart';
import '../widgets/deal_overview.dart';
import '../widgets/deal_quotes.dart';
import '../widgets/deal_timeline.dart';
import '../widgets/form_fields.dart';
import '../widgets/lookups.dart';
import 'deal_form_page.dart';

enum _Section { overview, timeline, quotes }

enum _Menu { edit, assign, reopen, delete }

class DealDetailPage extends StatefulWidget {
  const DealDetailPage({super.key, required this.dealId});

  final String dealId;

  @override
  State<DealDetailPage> createState() => _DealDetailPageState();
}

class _DealDetailPageState extends State<DealDetailPage> {
  var _section = _Section.overview;

  Future<void> _onMenu(_Menu action, Deal deal) async {
    final desk = SalesDesk.of(context);
    switch (action) {
      case _Menu.edit:
        context.push<void>(DealFormPage(deal: deal));
      case _Menu.assign:
        context.sheet<void>((_) => _AssignSheet(deal));
      case _Menu.reopen:
        desk.moveDeal(deal, DealStage.negotiation);
      case _Menu.delete:
        final confirmed = await context.confirm(
          title: 'Delete this deal?',
          message: 'Its activities and quotes stay in the history.',
          action: 'Delete',
        );
        if (!confirmed || !mounted) return;
        desk.deleteDeal(deal);
        context
          ..undoToast('Deal deleted', () => desk.restoreDeal(deal))
          ..pop<void>();
    }
  }

  @override
  Widget build(BuildContext context) {
    final deal = context.deal(widget.dealId);
    if (deal == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.delete_outline_rounded,
          title: 'This deal was deleted',
        ),
      );
    }
    final access = context.access;
    final canEdit = access.canEdit(deal);
    return Scaffold(
      appBar: AppBar(
        actions: [
          if (canEdit)
            PopupMenuButton<_Menu>(
              tooltip: 'More',
              onSelected: (a) => _onMenu(a, deal),
              itemBuilder: (_) => [
                const PopupMenuItem(value: _Menu.edit, child: Text('Edit')),
                if (access.isManager)
                  const PopupMenuItem(
                    value: _Menu.assign,
                    child: Text('Change owner'),
                  ),
                if (!deal.stage.isOpen)
                  const PopupMenuItem(
                    value: _Menu.reopen,
                    child: Text('Reopen'),
                  ),
                if (access.isManager)
                  const PopupMenuItem(
                    value: _Menu.delete,
                    child: Text('Delete'),
                  ),
              ],
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
        children: [
          DealHeader(deal),
          const SizedBox(height: 20),
          SegmentedButton<_Section>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: _Section.overview, label: Text('Overview')),
              ButtonSegment(value: _Section.timeline, label: Text('Timeline')),
              ButtonSegment(value: _Section.quotes, label: Text('Quotes')),
            ],
            selected: {_section},
            onSelectionChanged: (s) => setState(() => _section = s.first),
          ),
          switch (_section) {
            _Section.overview => DealOverview(deal),
            _Section.timeline => DealTimeline(deal),
            _Section.quotes => DealQuotes(deal),
          },
        ],
      ),
      bottomNavigationBar: canEdit && deal.stage.isOpen
          ? BottomBar(
              child: Row(
                spacing: 12,
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => context.sheet<void>(
                        (_) => CloseDealSheet(deal, won: false),
                      ),
                      child: const Text('Mark lost'),
                    ),
                  ),
                  Expanded(
                    child: FilledButton(
                      onPressed: () => context.sheet<void>(
                        (_) => CloseDealSheet(deal, won: true),
                      ),
                      child: const Text('Mark won'),
                    ),
                  ),
                ],
              ),
            )
          : null,
    );
  }
}

class _AssignSheet extends StatelessWidget {
  const _AssignSheet(this.deal);

  final Deal deal;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text('Change owner', style: context.text.titleLarge),
      const SizedBox(height: 8),
      for (final member in context.watch<CollectionCubit<Member>>().items)
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Avatar(context.memberName(member.id), size: 38),
          title: Text(context.memberName(member.id)),
          trailing: member.id == deal.ownerId
              ? Icon(Icons.check_rounded, color: context.colors.primary)
              : null,
          onTap: () {
            SalesDesk.of(context).assignDeal(deal, member);
            context.pop<void>();
          },
        ),
    ],
  );
}
