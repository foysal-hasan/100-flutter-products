import 'package:helpdesk/core/core.dart';

import '../../domain/people.dart';
import '../../domain/ticket.dart';
import '../../domain/ticket_actions.dart';
import '../../domain/ticket_view.dart';
import '../desk.dart';
import '../widgets/pickers.dart';
import '../widgets/queue_header.dart';
import '../widgets/ticket_row.dart';
import 'alerts_page.dart';
import 'desk_settings.dart';
import 'ticket_form_page.dart';
import 'view_editor_page.dart';

class QueuePage extends StatefulWidget {
  const QueuePage({super.key});

  @override
  State<QueuePage> createState() => _QueuePageState();
}

class _QueuePageState extends State<QueuePage> {
  final _search = TextEditingController();
  final _selected = <String>{};
  late TicketView _view = TicketView.builtIn.firstWhere(
    (v) => v.id == Desk.read(context).prefs.homeView,
    orElse: () => TicketView.builtIn.first,
  );

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _show(TicketView view) => setState(() {
    _view = view;
    _selected.clear();
  });

  void _toggle(String id) => setState(
    () => _selected.contains(id) ? _selected.remove(id) : _selected.add(id),
  );

  Future<void> _editView() async {
    final result = await context.push<TicketView>(ViewEditorPage(view: _view));
    if (result != null && mounted) _show(result);
  }

  Future<void> _bulk(
    Ticket Function(Ticket t, DateTime now) change,
    String verb,
  ) async {
    final before = Desk.read(
      context,
    ).tickets.where((t) => _selected.contains(t.id)).toList();
    final now = DateTime.now();
    context.saveTickets(
      [for (final t in before) change(t, now)],
      '${before.length} ${before.length == 1 ? 'ticket' : 'tickets'} $verb',
      previous: before,
    );
    setState(_selected.clear);
  }

  Future<void> _bulkAssign() async {
    final desk = Desk.read(context);
    final tickets = desk.tickets
        .where((t) => _selected.contains(t.id))
        .toList();
    final id = await pickAssignee(context, tickets);
    if (id == null || !mounted) return;
    final name = desk.agentName(id);
    await _bulk(
      (t, now) => t.assignTo(id, name, meId, now),
      id.isEmpty ? 'unassigned' : 'assigned to $name',
    );
  }

  @override
  Widget build(BuildContext context) {
    final desk = Desk.watch(context);
    final custom = context.watch<CollectionCubit<TicketView>>().items;
    final views = [...TicketView.builtIn, ...custom];
    final selecting = _selected.isNotEmpty;
    return Scaffold(
      appBar: selecting
          ? AppBar(
              leading: IconButton(
                tooltip: 'Clear selection',
                onPressed: () => setState(_selected.clear),
                icon: const Icon(Icons.close_rounded),
              ),
              title: Text('${_selected.length} selected'),
              actions: [
                IconButton(
                  tooltip: 'Assign',
                  onPressed: _bulkAssign,
                  icon: const Icon(Icons.person_add_alt_rounded),
                ),
                PopupMenuButton<Priority>(
                  tooltip: 'Set priority',
                  icon: const Icon(Icons.flag_outlined),
                  itemBuilder: (_) => [
                    for (final p in Priority.values)
                      PopupMenuItem(value: p, child: Text(p.label)),
                  ],
                  onSelected: (p) => _bulk(
                    (t, now) => t.changePriority(p, meId, now),
                    'set to ${p.label}',
                  ),
                ),
                IconButton(
                  tooltip: 'Solve',
                  onPressed: () => _bulk(
                    (t, now) => t.changeStatus(TicketStatus.solved, meId, now),
                    'solved',
                  ),
                  icon: const Icon(Icons.done_all_rounded),
                ),
              ],
            )
          : AppBar(
              title: const Text('Queue'),
              actions: [
                IconButton(
                  tooltip: 'Alerts',
                  onPressed: () => context.push<void>(const AlertsPage()),
                  icon: Badge.count(
                    count: desk.unseenAlerts,
                    isLabelVisible: desk.unseenAlerts > 0,
                    child: const Icon(Icons.notifications_none_rounded),
                  ),
                ),
                IconButton(
                  tooltip: 'Settings',
                  onPressed: () => context.push<void>(const DeskSettings()),
                  icon: Avatar(desk.agentName(meId), size: 30),
                ),
                const SizedBox(width: Gap.xs),
              ],
            ),
      floatingActionButton: selecting
          ? null
          : FloatingActionButton.extended(
              heroTag: 'new_ticket',
              onPressed: () => context.push<void>(const TicketFormPage()),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Ticket'),
            ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 8, 10),
            child: Row(
              children: [
                Expanded(
                  child: SearchField(
                    controller: _search,
                    hint: 'Subject, customer, tag or #',
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                IconButton(
                  tooltip: 'Edit view',
                  onPressed: _editView,
                  icon: const Icon(Icons.tune_rounded),
                ),
              ],
            ),
          ),
          ViewStrip(
            views: [...views, if (!views.any((v) => v.id == _view.id)) _view],
            selected: _view,
            countOf: (v) => desk.view(v).length,
            onSelected: _show,
          ),
          const SizedBox(height: 10),
          Expanded(
            child: CollectionView<Ticket>(
              builder: (context, _) {
                final visible = desk.view(_view, query: _search.text);
                if (visible.isEmpty) {
                  final filtered = _search.text.isNotEmpty || !_view.isBuiltIn;
                  return EmptyState(
                    icon: filtered
                        ? Icons.filter_alt_off_outlined
                        : Icons.inbox_rounded,
                    title: filtered ? 'No matching tickets' : 'All clear',
                    message: filtered
                        ? 'Nothing in "${_view.name}" fits these filters.'
                        : 'There is nothing in "${_view.name}" right now.',
                    actionLabel: filtered ? 'Clear filters' : null,
                    onAction: () {
                      _search.clear();
                      _show(TicketView.builtIn.first);
                    },
                  );
                }
                return RefreshIndicator(
                  onRefresh: context.read<CollectionCubit<Ticket>>().load,
                  child: ListView.builder(
                    padding: const EdgeInsets.only(bottom: 96),
                    itemCount: visible.length + 1,
                    itemBuilder: (_, i) {
                      if (i == 0) {
                        return QueueCaption(
                          count: visible.length,
                          sort: _view.sort,
                          canSelect: desk.can(Permission.bulkEdit),
                        );
                      }
                      final t = visible[i - 1];
                      return TicketRow(
                        t,
                        key: ValueKey(t.id),
                        selected: _selected.contains(t.id),
                        onTap: selecting ? () => _toggle(t.id) : null,
                        onLongPress: desk.can(Permission.bulkEdit)
                            ? () => _toggle(t.id)
                            : null,
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
