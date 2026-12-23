import 'package:helpdesk/core/core.dart';

import '../../domain/people.dart';
import '../../domain/sla.dart';
import '../../domain/ticket.dart';
import '../../domain/ticket_view.dart';
import '../desk.dart';
import '../widgets/pickers.dart';
import '../widgets/sla_timer.dart';

/// Edits the filters of a queue view. Pops the view to show.
class ViewEditorPage extends StatefulWidget {
  const ViewEditorPage({super.key, required this.view});

  final TicketView view;

  @override
  State<ViewEditorPage> createState() => _ViewEditorPageState();
}

class _ViewEditorPageState extends State<ViewEditorPage> {
  static const _unsaved = 'filtered';

  late TicketView _view = widget.view;
  late final _name = TextEditingController(
    text: _isSaved ? widget.view.name : '',
  );

  bool get _isSaved => !widget.view.isBuiltIn && widget.view.id != _unsaved;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _apply() => context.pop(
    _view == widget.view
        ? _view
        : _view.copyWith(id: _unsaved, name: 'Filtered'),
  );

  void _save() {
    final name = _name.text.trim();
    if (name.isEmpty) {
      context.toast('Name the view to save it');
      return;
    }
    final cubit = context.read<CollectionCubit<TicketView>>();
    final view = _view.copyWith(id: _isSaved ? _view.id : newId(), name: name);
    _isSaved ? cubit.update(view) : cubit.add(view);
    context.pop(view);
  }

  void _delete() {
    context.removeWithUndo<TicketView>(widget.view, 'View deleted');
    context.pop(TicketView.builtIn.first);
  }

  @override
  Widget build(BuildContext context) {
    final desk = Desk.watch(context);
    final count = desk.view(_view).length;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Filter queue'),
        actions: [
          TextButton(
            onPressed: () => setState(
              () => _view = TicketView(id: _view.id, name: _view.name),
            ),
            child: const Text('Reset'),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton(
            onPressed: _apply,
            child: Text('Show $count ${count == 1 ? 'ticket' : 'tickets'}'),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          const SectionHeader('Status', padding: EdgeInsets.only(bottom: 10)),
          FilterChips<TicketStatus>(
            values: TicketStatus.values,
            selected: _view.statuses,
            labelOf: (s) => s.label,
            onChanged: (v) =>
                setState(() => _view = _view.copyWith(statuses: v)),
          ),
          const SectionHeader('Priority'),
          FilterChips<Priority>(
            values: Priority.values,
            selected: _view.priorities,
            labelOf: (p) => p.label,
            onChanged: (v) =>
                setState(() => _view = _view.copyWith(priorities: v)),
          ),
          const SectionHeader('Topic'),
          FilterChips<Topic>(
            values: Topic.values,
            selected: _view.topics,
            labelOf: (t) => t.label,
            onChanged: (v) => setState(() => _view = _view.copyWith(topics: v)),
          ),
          const SectionHeader('SLA'),
          FilterChips<SlaState>(
            values: const [
              SlaState.onTrack,
              SlaState.atRisk,
              SlaState.breached,
              SlaState.paused,
            ],
            selected: _view.slaStates,
            labelOf: (s) => SlaStyle.of(s).label,
            onChanged: (v) =>
                setState(() => _view = _view.copyWith(slaStates: v)),
          ),
          const SizedBox(height: Gap.xl),
          DropdownButtonFormField<String?>(
            key: ValueKey('assignee_${_view.assigneeId}'),
            initialValue: _view.assigneeId,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Assignee'),
            items: [
              const DropdownMenuItem(child: Text('Anyone')),
              const DropdownMenuItem(value: '', child: Text('Unassigned')),
              for (final a in desk.agents)
                DropdownMenuItem(value: a.id, child: Text(a.name)),
            ],
            onChanged: (v) =>
                setState(() => _view = _view.copyWith(assigneeId: () => v)),
          ),
          const SizedBox(height: Gap.lg),
          DropdownButtonFormField<TicketSort>(
            key: ValueKey('sort_${_view.sort.name}'),
            initialValue: _view.sort,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Sort by'),
            items: [
              for (final s in TicketSort.values)
                DropdownMenuItem(value: s, child: Text(s.label)),
            ],
            onChanged: (v) => setState(() => _view = _view.copyWith(sort: v)),
          ),
          SectionHeader(_isSaved ? 'Saved view' : 'Save as a view'),
          Row(
            spacing: Gap.md,
            children: [
              Expanded(
                child: TextField(
                  controller: _name,
                  maxLength: 24,
                  decoration: const InputDecoration(
                    hintText: 'View name',
                    counterText: '',
                  ),
                ),
              ),
              OutlinedButton(
                onPressed: _save,
                child: Text(_isSaved ? 'Update' : 'Save'),
              ),
              if (_isSaved)
                IconButton(
                  tooltip: 'Delete view',
                  onPressed: _delete,
                  icon: const Icon(Icons.delete_outline_rounded),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
