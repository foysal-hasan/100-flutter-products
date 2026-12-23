import 'package:staffly/core/core.dart';

import '../../domain/onboarding.dart';
import '../cubits/people_desk.dart';
import '../widgets/blocks.dart';
import '../widgets/form_fields.dart';
import '../widgets/person_bits.dart';
import '../widgets/tone_pill.dart';

class OnboardingListPage extends StatelessWidget {
  const OnboardingListPage({super.key});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final access = context.access;
    final items =
        context
            .watch<CollectionCubit<Onboarding>>()
            .items
            .where((o) => access.canSeePrivate(o.employeeId))
            .toList()
          ..sort((a, b) => b.startDate.compareTo(a.startDate));
    return Scaffold(
      appBar: AppBar(title: const Text('Onboarding')),
      body: items.isEmpty
          ? const EmptyState(
              icon: Icons.checklist_rounded,
              title: 'Nobody is starting',
              message: 'New hires on your team appear here.',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
              children: [
                for (final o in items)
                  if (context.employee(o.employeeId) case final e?)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: AppCard(
                        onTap: () => context.push<void>(
                          OnboardingDetailPage(onboardingId: o.id),
                        ),
                        child: Row(
                          spacing: 14,
                          children: [
                            ProgressRing(
                              value: o.progress,
                              size: 60,
                              thickness: 5,
                              color: o.isComplete
                                  ? const Color(0xFF059669)
                                  : null,
                              child: Avatar(e.name),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(e.name, style: context.text.titleMedium),
                                  Muted(
                                    'Started ${Fmt.dayMonth(o.startDate)}, ${o.doneCount} of ${o.tasks.length} done',
                                  ),
                                ],
                              ),
                            ),
                            if (o.isComplete)
                              const TonePill(
                                'Complete',
                                color: Color(0xFF059669),
                              )
                            else if (o.overdueCount(now) > 0)
                              TonePill(
                                '${o.overdueCount(now)} late',
                                color: context.colors.error,
                              ),
                          ],
                        ),
                      ),
                    ),
              ],
            ),
    );
  }
}

class OnboardingDetailPage extends StatelessWidget {
  const OnboardingDetailPage({super.key, required this.onboardingId});

  final String onboardingId;

  @override
  Widget build(BuildContext context) {
    final onboarding = context.watch<CollectionCubit<Onboarding>>().byId(
      onboardingId,
    );
    final employee = onboarding == null
        ? null
        : context.employee(onboarding.employeeId);
    if (onboarding == null || employee == null) {
      return Scaffold(appBar: AppBar());
    }
    final now = DateTime.now();
    final access = context.access;
    final canManage = access.manages(employee.id);
    bool canToggle(OnboardingTask t) =>
        canManage ||
        employee.id == access.selfId && t.owner == TaskOwner.newHire;
    return Scaffold(
      appBar: AppBar(title: const Text('Onboarding')),
      floatingActionButton: canManage
          ? FloatingActionButton.extended(
              heroTag: 'new_task',
              onPressed: () =>
                  context.sheet<void>((_) => _TaskSheet(onboarding)),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Task'),
            )
          : null,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
        children: [
          RowGroup(
            children: [
              PersonTile(employee),
              Padding(
                padding: const EdgeInsets.all(14),
                child: ShareRow(
                  label: 'Started ${Fmt.date(onboarding.startDate)}',
                  value: Fmt.percent(onboarding.progress),
                  share: onboarding.progress,
                  color: context.colors.tertiary,
                ),
              ),
            ],
          ),
          const SectionHeader('Checklist'),
          RowGroup(
            children: [
              for (final (i, t) in onboarding.tasks.indexed)
                CheckboxListTile(
                  value: t.isDone,
                  controlAffinity: ListTileControlAffinity.leading,
                  onChanged: canToggle(t)
                      ? (_) => PeopleDesk.of(context).toggleTask(onboarding, i)
                      : null,
                  title: Text(
                    t.title,
                    style: context.text.titleSmall?.copyWith(
                      decoration: t.isDone ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  subtitle: Text(
                    t.isDone
                        ? 'Done by ${t.doneBy}, ${Fmt.dayMonth(t.doneAt!)}'
                        : '${t.owner.label}, due ${Fmt.dayMonth(onboarding.dueDate(t))}',
                    style: context.text.bodySmall?.copyWith(
                      color: onboarding.isOverdue(t, now)
                          ? context.colors.error
                          : context.colors.onSurfaceVariant,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TaskSheet extends StatefulWidget {
  const _TaskSheet(this.onboarding);

  final Onboarding onboarding;

  @override
  State<_TaskSheet> createState() => _TaskSheetState();
}

class _TaskSheetState extends State<_TaskSheet> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();
  var _owner = TaskOwner.manager;
  var _day = 7;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    context.read<CollectionCubit<Onboarding>>().update(
      widget.onboarding.add(
        OnboardingTask(title: _title.text.trim(), owner: _owner, day: _day),
      ),
    );
    PeopleDesk.of(
      context,
    ).log('Onboarding', 'Added the task "${_title.text.trim()}"');
    context.pop<void>();
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Text('Add a task', style: context.text.titleLarge),
        TextFormField(
          controller: _title,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(labelText: 'What has to happen?'),
          validator: Validators.required,
        ),
        WrapChips<TaskOwner>(
          values: TaskOwner.values,
          selected: _owner,
          labelOf: (o) => o.label,
          onSelected: (o) => setState(() => _owner = o),
        ),
        WrapChips<int>(
          values: const [0, 1, 7, 14, 30, 90],
          selected: _day,
          labelOf: (d) => d == 0 ? 'First day' : 'Day $d',
          onSelected: (d) => setState(() => _day = d),
        ),
        FilledButton(onPressed: _save, child: const Text('Add task')),
      ],
    ),
  );
}
