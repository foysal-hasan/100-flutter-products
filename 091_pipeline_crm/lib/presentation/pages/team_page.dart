import 'package:pipeline_crm/core/core.dart';

import '../../domain/deal.dart';
import '../../domain/team.dart';
import '../cubits/preferences_cubit.dart';
import '../cubits/sales_desk.dart';
import '../widgets/lookups.dart';

/// Quarter standings. Managers set targets here.
class TeamPage extends StatelessWidget {
  const TeamPage({super.key});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final results = leaderboard(
      context.watch<CollectionCubit<Member>>().items,
      context.watch<CollectionCubit<Deal>>().items,
      now,
    );
    final canEdit = context.access.isManager;
    final start = quarterStart(now);
    final end = DateTime(start.year, start.month + 3, 0);
    final daysLeft = end.difference(now.dateOnly).inDays;
    return Scaffold(
      appBar: AppBar(title: const Text('Team and targets')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
        children: [
          Text(
            '${Fmt.dayMonth(start)} to ${Fmt.date(end)} · ${daysLeft == 0 ? 'last day' : '$daysLeft days left'}',
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 14),
          for (final (i, r) in results.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _MemberCard(
                rank: i + 1,
                result: r,
                onEdit: canEdit
                    ? () => context.sheet<void>((_) => _TargetSheet(r.member))
                    : null,
              ),
            ),
          if (!canEdit)
            Text(
              'Only sales managers can change targets.',
              textAlign: TextAlign.center,
              style: context.text.bodySmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
        ],
      ),
    );
  }
}

class _MemberCard extends StatelessWidget {
  const _MemberCard({required this.rank, required this.result, this.onEdit});

  final int rank;
  final MemberResult result;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final name = context.memberName(result.member.id);
    final reached = result.attainment >= 1;
    final color = reached ? const Color(0xFF059669) : context.colors.primary;
    return AppCard(
      onTap: onEdit,
      child: Column(
        spacing: 14,
        children: [
          Row(
            spacing: 12,
            children: [
              Badge(
                label: Text('$rank'),
                backgroundColor: rank == 1
                    ? const Color(0xFFD97706)
                    : context.colors.onSurfaceVariant,
                child: Avatar(name, size: 44),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.titleMedium,
                    ),
                    Text(
                      '${result.openCount} open · ${context.money(result.weighted)} weighted',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.bodySmall?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                Fmt.percent(result.attainment),
                style: context.text.titleLarge?.copyWith(color: color),
              ),
            ],
          ),
          LinearProgressIndicator(
            value: result.attainment.clamp(0.0, 1.0),
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
            color: color,
            backgroundColor: color.withValues(alpha: 0.14),
          ),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${context.money(result.won)} won',
                  style: context.text.titleSmall,
                ),
              ),
              Text(
                'Target ${context.money(result.member.target)}',
                style: context.text.bodyMedium?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
              if (onEdit != null) ...[
                const SizedBox(width: 6),
                Icon(
                  Icons.edit_outlined,
                  size: 16,
                  color: context.colors.primary,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _TargetSheet extends StatefulWidget {
  const _TargetSheet(this.member);

  final Member member;

  @override
  State<_TargetSheet> createState() => _TargetSheetState();
}

class _TargetSheetState extends State<_TargetSheet> {
  final _form = GlobalKey<FormState>();
  late final _target = TextEditingController(
    text: widget.member.target.toStringAsFixed(0),
  );

  @override
  void dispose() {
    _target.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    SalesDesk.of(
      context,
    ).setTarget(widget.member, double.parse(_target.text.replaceAll(',', '')));
    context.pop<void>();
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        Text(
          'Quarterly target of ${context.memberName(widget.member.id)}',
          style: context.text.titleLarge,
        ),
        TextFormField(
          controller: _target,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Won value'),
          validator: Validators.number(min: 1, max: 1e9),
        ),
        FilledButton(onPressed: _save, child: const Text('Save target')),
      ],
    ),
  );
}
