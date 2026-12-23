import 'package:fastwindow/core/core.dart';

import '../../domain/challenge.dart';
import '../widgets/fast_context.dart';
import '../widgets/fields.dart';
import '../widgets/layout.dart';

class ChallengesPage extends StatelessWidget {
  const ChallengesPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Challenges')),
    bottomNavigationBar: BottomAction(
      label: 'New challenge',
      icon: Icons.add_rounded,
      onPressed: () => context.sheet<void>((_) => const ChallengeSheet()),
    ),
    body: CollectionView<Challenge>(
      empty: const EmptyState(
        icon: Icons.flag_outlined,
        title: 'No challenges',
        message: 'Pick a small target and an end date.',
      ),
      builder: (context, all) {
        final now = DateTime.now();
        final groups = <ChallengeStatus, List<Challenge>>{};
        for (final challenge in all) {
          final status = challengeStatus(
            challenge,
            context.hitsOf(challenge).length,
            now,
          );
          (groups[status] ??= []).add(challenge);
        }
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          children: [
            for (final (status, title) in const [
              (ChallengeStatus.running, 'Running'),
              (ChallengeStatus.done, 'Complete'),
              (ChallengeStatus.over, 'Ended'),
            ])
              if (groups[status] case final list?) ...[
                SectionHeader(
                  title,
                  padding: const EdgeInsets.only(top: 10, bottom: 12),
                ),
                for (final challenge in list)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _ChallengeCard(challenge: challenge, status: status),
                  ),
              ],
          ],
        );
      },
    ),
  );
}

class _ChallengeCard extends StatelessWidget {
  const _ChallengeCard({required this.challenge, required this.status});

  final Challenge challenge;
  final ChallengeStatus status;

  @override
  Widget build(BuildContext context) {
    final hits = context.hitsOf(challenge).length;
    final now = DateTime.now();
    final color = switch (status) {
      ChallengeStatus.running => context.colors.primary,
      ChallengeStatus.done => context.colors.tertiary,
      ChallengeStatus.over => context.colors.onSurfaceVariant,
    };
    final left = challenge.daysLeft(now);
    return AppCard(
      onTap: () =>
          context.sheet<void>((_) => ChallengeSheet(challenge: challenge)),
      child: Row(
        children: [
          ProgressRing(
            value: hits / challenge.target,
            size: 68,
            thickness: 8,
            color: color,
            child: status == ChallengeStatus.done
                ? Icon(Icons.emoji_events_rounded, color: color)
                : Text('$hits', style: context.text.titleLarge),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(challenge.title, style: context.text.titleMedium),
                Text(
                  '$hits of ${challenge.target} ${challenge.kind.unit}',
                  style: context.text.bodyMedium,
                ),
                const SizedBox(height: 2),
                Text(switch (status) {
                  ChallengeStatus.running =>
                    left == 0
                        ? 'Last day'
                        : '$left ${left == 1 ? 'day' : 'days'} left',
                  _ =>
                    '${Fmt.dayMonth(challenge.from)} to ${Fmt.dayMonth(challenge.to)}',
                }, style: context.text.labelMedium?.copyWith(color: color)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Adds or edits a challenge.
class ChallengeSheet extends StatefulWidget {
  const ChallengeSheet({super.key, this.challenge});

  final Challenge? challenge;

  @override
  State<ChallengeSheet> createState() => _ChallengeSheetState();
}

class _ChallengeSheetState extends State<ChallengeSheet> {
  final _form = GlobalKey<FormState>();
  late final Challenge? _old = widget.challenge;
  late final _title = TextEditingController(text: _old?.title);
  late ChallengeKind _kind = _old?.kind ?? ChallengeKind.fasts;
  late int _target = _old?.target ?? 5;
  late final DateTime _from = _old?.from ?? DateTime.now().dateOnly;
  late DateTime _to =
      _old?.to ?? DateTime(_from.year, _from.month, _from.day + 13);

  /// Days available, both ends included.
  int get _days =>
      DateTime.utc(
        _to.year,
        _to.month,
        _to.day,
      ).difference(DateTime.utc(_from.year, _from.month, _from.day)).inDays +
      1;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final challenge = Challenge(
      id: _old?.id ?? newId(),
      kind: _kind,
      title: _title.text.trim(),
      target: _target,
      from: _from,
      to: _to,
    );
    final cubit = context.read<CollectionCubit<Challenge>>();
    context.pop<void>();
    await (_old == null ? cubit.add(challenge) : cubit.update(challenge));
  }

  @override
  Widget build(BuildContext context) {
    final old = _old;
    final isPossible = _target <= _days;
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            old == null ? 'New challenge' : 'Edit challenge',
            style: context.text.headlineSmall,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _title,
            maxLength: 40,
            validator: Validators.required,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(labelText: 'Name'),
          ),
          const FieldLabel('Count', top: 6),
          WrapChoice<ChallengeKind>(
            values: ChallengeKind.values,
            selected: _kind,
            labelOf: (k) => k.label,
            onSelected: (k) => setState(() => _kind = k),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Target in ${_kind.unit}',
                  style: context.text.titleMedium,
                ),
              ),
              QuantityStepper(
                value: _target,
                max: 60,
                onChanged: (n) => setState(() => _target = n),
              ),
            ],
          ),
          const SizedBox(height: 16),
          DateTimeField(
            label: 'Last day',
            value: _to,
            withTime: false,
            firstDate: _from,
            onChanged: (d) => setState(() => _to = d),
          ),
          const SizedBox(height: 8),
          Text(
            isPossible
                ? '$_days days from ${Fmt.dayMonth(_from)}'
                : 'Only $_days days: choose a later end or a smaller target',
            style: context.text.bodySmall?.copyWith(
              color: isPossible
                  ? context.colors.onSurfaceVariant
                  : context.colors.error,
            ),
          ),
          const SizedBox(height: 18),
          FilledButton(
            onPressed: isPossible ? _save : null,
            child: const Text('Save challenge'),
          ),
          if (old != null)
            TextButton(
              onPressed: () => context
                ..removeWithUndo<Challenge>(old, 'Challenge deleted')
                ..pop<void>(),
              child: const Text('Delete challenge'),
            ),
        ],
      ),
    );
  }
}
