import 'package:helpdesk/core/core.dart';

import '../../domain/people.dart';
import '../../domain/sla.dart';
import '../../domain/ticket.dart';
import '../desk.dart';
import '../widgets/pickers.dart';

/// Response and resolution targets per priority.
class SlaPage extends StatelessWidget {
  const SlaPage({super.key});

  @override
  Widget build(BuildContext context) {
    final desk = Desk.watch(context);
    final canEdit = desk.can(Permission.editSla);
    return Scaffold(
      appBar: AppBar(title: const Text('SLA targets')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          if (!canEdit)
            const RoleNotice('Only admins can change targets.')
          else
            Padding(
              padding: const EdgeInsets.only(bottom: Gap.lg),
              child: Text(
                'Changes apply at once to every open ticket. Time spent waiting '
                'on the customer never counts.',
                style: context.text.bodyMedium,
              ),
            ),
          for (final priority in Priority.values)
            Padding(
              padding: const EdgeInsets.only(bottom: Gap.md),
              child: _PolicyCard(
                SlaPolicy.of(priority, desk.policies),
                enabled: canEdit,
              ),
            ),
          Text(
            'Office hours are Monday to Friday, '
            '${OfficeHours.opens}:00 to ${OfficeHours.closes}:00.',
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _PolicyCard extends StatelessWidget {
  const _PolicyCard(this.policy, {required this.enabled});

  final SlaPolicy policy;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    void save(SlaPolicy next) =>
        context.read<CollectionCubit<SlaPolicy>>().update(next);
    return Card(
      child: Column(
        children: [
          Container(height: 4, color: policy.priority.color),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Column(
              spacing: Gap.sm,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    policy.priority.label,
                    style: context.text.titleMedium,
                  ),
                ),
                _Hours(
                  'First reply',
                  policy.responseHours,
                  max: policy.resolutionHours,
                  onChanged: enabled
                      ? (v) => save(policy.copyWith(responseHours: v))
                      : null,
                ),
                _Hours(
                  'Resolution',
                  policy.resolutionHours,
                  min: policy.responseHours,
                  max: 240,
                  onChanged: enabled
                      ? (v) => save(policy.copyWith(resolutionHours: v))
                      : null,
                ),
              ],
            ),
          ),
          SwitchListTile(
            title: const Text('Count office hours only'),
            value: policy.officeHoursOnly,
            onChanged: enabled
                ? (v) => save(policy.copyWith(officeHoursOnly: v))
                : null,
          ),
        ],
      ),
    );
  }
}

class _Hours extends StatelessWidget {
  const _Hours(
    this.label,
    this.value, {
    required this.max,
    required this.onChanged,
    this.min = 1,
  });

  final String label;
  final int value;
  final int min;
  final int max;
  final ValueChanged<int>? onChanged;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(child: Text(label)),
      if (onChanged == null)
        Text(
          value == 1 ? '1 hour' : '$value hours',
          style: context.text.titleSmall,
        )
      else ...[
        QuantityStepper(
          value: value,
          min: min,
          max: max,
          onChanged: onChanged!,
        ),
        const SizedBox(width: Gap.sm),
        Text(value == 1 ? 'hour' : 'hours', style: context.text.bodySmall),
      ],
    ],
  );
}
