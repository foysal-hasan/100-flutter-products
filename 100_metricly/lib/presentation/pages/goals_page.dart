import 'package:metricly/core/core.dart';

import '../../domain/access.dart';
import '../../domain/library.dart';
import '../../domain/metric.dart';
import '../board.dart';
import '../widgets/metric_widgets.dart';

class GoalsPage extends StatelessWidget {
  const GoalsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final canEdit = Board.watch(context).can(Permission.editGoals);
    return Scaffold(
      appBar: AppBar(title: const Text('Goals')),
      floatingActionButton: canEdit
          ? FloatingActionButton.extended(
              heroTag: 'new_goal',
              onPressed: () => context.sheet<void>((_) => const GoalForm()),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Goal'),
            )
          : null,
      body: CollectionView<Goal>(
        empty: const EmptyState(
          icon: Icons.flag_circle_outlined,
          title: 'No goals yet',
          message: 'A goal shows every day whether you will make it.',
        ),
        builder: (context, goals) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
          children: [
            if (!canEdit) const RoleNotice('Only admins change goals.'),
            for (final g in goals)
              Padding(
                padding: const EdgeInsets.only(bottom: Gap.md),
                child: GoalCard(
                  g,
                  onTap: canEdit
                      ? () => context.sheet<void>((_) => GoalForm(goal: g))
                      : () => context.toast('Only admins change goals'),
                ),
              ),
            Text(
              'The pale bar shows where the goal is heading if the next days '
              'look like the last four weeks.',
              style: context.text.bodySmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class GoalForm extends StatefulWidget {
  const GoalForm({super.key, this.goal});

  final Goal? goal;

  @override
  State<GoalForm> createState() => _GoalFormState();
}

class _GoalFormState extends State<GoalForm> {
  final _form = GlobalKey<FormState>();
  late Metric _metric = widget.goal?.metric ?? Metric.revenue;
  late GoalSpan _span = widget.goal?.span ?? GoalSpan.month;
  late Channel? _channel = widget.goal?.channel;
  late final _target = TextEditingController(
    text: widget.goal == null
        ? ''
        : (widget.goal!.target / (_metric.isMoney ? 100 : 1))
              .round()
              .toString(),
  );

  @override
  void dispose() {
    _target.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final target =
        double.parse(_target.text.trim().replaceAll(',', '')) *
        (_metric.isMoney ? 100 : 1);
    context
      ..store<Goal>(
        Goal(
          id: widget.goal?.id ?? newId(),
          metric: _metric,
          span: _span,
          channel: _channel,
          target: target,
        ),
        isNew: widget.goal == null,
        log:
            'set the ${_metric.label.toLowerCase()} goal to '
            '${_metric.format(target)}',
      )
      ..pop<void>()
      ..toast('Goal saved');
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Gap.lg,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                widget.goal == null ? 'New goal' : 'Edit goal',
                style: context.text.titleLarge,
              ),
            ),
            if (widget.goal != null)
              IconButton(
                tooltip: 'Delete goal',
                onPressed: () => context
                  ..removeWithUndo<Goal>(
                    widget.goal!,
                    'the ${widget.goal!.metric.label.toLowerCase()} goal',
                  )
                  ..pop<void>(),
                icon: const Icon(Icons.delete_outline_rounded),
              ),
          ],
        ),
        ChoiceChips<Metric>(
          values: Goal.metrics,
          selected: _metric,
          labelOf: (m) => m.label,
          onSelected: (m) => setState(() => _metric = m),
        ),
        TextFormField(
          controller: _target,
          validator: Validators.number(min: 1, max: 1000000000),
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: 'Target',
            prefixText: _metric.isMoney ? r'$ ' : null,
          ),
        ),
        SegmentedButton<GoalSpan>(
          showSelectedIcon: false,
          segments: [
            for (final s in GoalSpan.values)
              ButtonSegment(value: s, label: Text(s.label)),
          ],
          selected: {_span},
          onSelectionChanged: (s) => setState(() => _span = s.first),
        ),
        ChoiceChips<Channel?>(
          values: const [null, ...Channel.values],
          selected: _channel,
          labelOf: (c) => c?.label ?? 'All channels',
          onSelected: (c) => setState(() => _channel = c),
        ),
        FilledButton(onPressed: _save, child: const Text('Save goal')),
      ],
    ),
  );
}
