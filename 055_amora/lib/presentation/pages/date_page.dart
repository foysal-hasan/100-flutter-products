import 'package:flutter/services.dart';
import 'package:amora/core/core.dart';

import '../../domain/date_plan.dart';
import '../../domain/profile.dart';
import '../cubits/dates_cubit.dart';
import '../cubits/people_cubit.dart';
import '../safety/report_page.dart';
import '../safety/undo_toast.dart';
import '../widgets/chat_bubble.dart';
import '../widgets/portrait_view.dart';
import 'chat_page.dart';

/// One date: details to share with a friend before, a private note after.
class DatePage extends StatelessWidget {
  const DatePage({super.key, required this.id});

  final String id;

  void _share(BuildContext context, DatePlan plan, Profile person) {
    Clipboard.setData(
      ClipboardData(
        text:
            'I am meeting ${person.name} (${person.age}, from Amora) on '
            '${Fmt.pattern('EEEE d MMMM', plan.at)} at ${Fmt.time(plan.at)}.\n'
            'Where: ${plan.place}\nPlan: ${plan.idea}\n'
            'I will message you afterwards. Call me if I do not.',
      ),
    );
    context.toast('Copied. Paste it to someone you trust.');
  }

  void _cancel(BuildContext context, DatePlan plan) {
    final dates = context.read<DatesCubit>()..cancel(plan.id);
    showUndo(
      ScaffoldMessenger.of(context),
      'Date cancelled',
      () => dates.update(plan),
    );
  }

  @override
  Widget build(BuildContext context) {
    final plan = context.select((DatesCubit c) => c.byId(id));
    final person = plan == null
        ? null
        : context.watch<PeopleCubit>().byId(plan.profileId);
    if (plan == null || person == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.event_busy_rounded,
          title: 'This date is no longer here',
        ),
      );
    }
    final now = DateTime.now();
    final isOver = plan.isOver(now) && plan.status == DateStatus.accepted;
    return Scaffold(
      appBar: AppBar(title: Text('With ${person.firstName}')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          Center(child: PortraitAvatar(person.portrait, size: 116)),
          const SizedBox(height: 18),
          DateCard(plan, person: person),
          const SizedBox(height: 16),
          if (person.isMatch)
            OutlinedButton(
              onPressed: () => context.push<void>(ChatPage(id: person.id)),
              child: Text('Message ${person.firstName}'),
            ),
          if (plan.isUpcoming(now)) ...[
            const SectionHeader('Before you go'),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final tip in const [
                    'Meet in public and get there on your own.',
                    'Tell a friend where you are and when you will be back.',
                    'You can leave at any time, for any reason.',
                  ])
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 10,
                        children: [
                          Icon(
                            Icons.check_circle_rounded,
                            size: 19,
                            color: context.colors.tertiary,
                          ),
                          Expanded(child: Text(tip)),
                        ],
                      ),
                    ),
                  const SizedBox(height: 6),
                  FilledButton.icon(
                    onPressed: () => _share(context, plan, person),
                    icon: const Icon(Icons.copy_rounded, size: 20),
                    label: const Text('Copy plan for a friend'),
                  ),
                ],
              ),
            ),
            if (plan.canCancel(now))
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: TextButton(
                  onPressed: () => _cancel(context, plan),
                  child: const Text('Cancel date'),
                ),
              ),
          ],
          if (isOver) _Reflection(plan, person: person, key: ValueKey(plan.id)),
        ],
      ),
    );
  }
}

class _Reflection extends StatefulWidget {
  const _Reflection(this.plan, {super.key, required this.person});

  final DatePlan plan;
  final Profile person;

  @override
  State<_Reflection> createState() => _ReflectionState();
}

class _ReflectionState extends State<_Reflection> {
  late final _note = TextEditingController(text: widget.plan.note);
  late var _choice = widget.plan.afterglow;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _save() {
    context.read<DatesCubit>().reflect(widget.plan.id, _choice!, _note.text);
    FocusScope.of(context).unfocus();
    if (_choice == Afterglow.uneasy) {
      context.push<void>(
        ReportPage(
          targetId: widget.person.id,
          targetName: widget.person.firstName,
          blockId: widget.person.id,
          blockName: widget.person.firstName,
        ),
      );
    } else {
      context.toast('Saved, only for you');
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const SectionHeader('How did it go?'),
      Text(
        '${widget.person.firstName} never sees this.',
        style: context.text.bodyMedium?.copyWith(
          color: context.colors.onSurfaceVariant,
        ),
      ),
      const SizedBox(height: 12),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final option in Afterglow.values)
            ChoiceChip(
              label: Text(option.label),
              labelStyle: TextStyle(
                color: option == _choice
                    ? context.colors.onPrimary
                    : context.colors.onSurface,
              ),
              selected: option == _choice,
              onSelected: (_) => setState(() => _choice = option),
            ),
        ],
      ),
      const SizedBox(height: 16),
      TextField(
        controller: _note,
        minLines: 2,
        maxLines: 6,
        maxLength: 400,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(
          labelText: 'Things to remember',
          alignLabelWithHint: true,
        ),
      ),
      const SizedBox(height: 8),
      FilledButton(
        onPressed: _choice == null ? null : _save,
        child: const Text('Save'),
      ),
    ],
  );
}
