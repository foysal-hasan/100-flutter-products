import 'package:amora/core/core.dart';

import '../../domain/date_plan.dart';
import '../../domain/message_risk.dart';
import '../../domain/profile.dart';
import '../cubits/dates_cubit.dart';
import '../pages/date_page.dart';
import '../safety/report_page.dart';

class ChatBubble extends StatelessWidget {
  const ChatBubble({
    super.key,
    required this.person,
    required this.line,
    required this.showsRisk,
  });

  final Profile person;
  final ChatLine line;
  final bool showsRisk;

  @override
  Widget build(BuildContext context) {
    final mine = line.isMine;
    final risk = showsRisk && !mine ? riskOf(line.text) : null;
    final plan = line.dateId == null
        ? null
        : context.watch<DatesCubit>().byId(line.dateId!);
    const round = Radius.circular(22);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: mine
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: [
          if (plan != null)
            DateCard(plan, person: person)
          else
            Container(
              constraints: const BoxConstraints(maxWidth: 290),
              padding: const EdgeInsets.fromLTRB(16, 11, 16, 11),
              decoration: BoxDecoration(
                color: mine
                    ? context.colors.primary
                    : context.colors.surfaceContainerLowest,
                borderRadius: BorderRadius.only(
                  topLeft: round,
                  topRight: round,
                  bottomLeft: mine ? round : const Radius.circular(6),
                  bottomRight: mine ? const Radius.circular(6) : round,
                ),
              ),
              child: Text(
                line.text,
                style: context.text.bodyLarge?.copyWith(
                  color: mine ? context.colors.onPrimary : null,
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(6, 4, 6, 0),
            child: Text(
              Fmt.ago(line.at),
              style: context.text.labelSmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ),
          if (risk != null) _RiskNote(risk, person: person, text: line.text),
        ],
      ),
    );
  }
}

class _RiskNote extends StatelessWidget {
  const _RiskNote(this.risk, {required this.person, required this.text});

  final MessageRisk risk;
  final Profile person;
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(top: 8),
    constraints: const BoxConstraints(maxWidth: 320),
    padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
    decoration: BoxDecoration(
      color: context.colors.error.withValues(alpha: 0.09),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          spacing: 8,
          children: [
            Icon(Icons.shield_outlined, size: 20, color: context.colors.error),
            Expanded(
              child: Text('Be careful here', style: context.text.titleSmall),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(risk.advice, style: context.text.bodyMedium),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: () => context.push<void>(
              ReportPage(
                targetId: person.id,
                targetName: person.firstName,
                quote: text,
                blockId: person.id,
                blockName: person.firstName,
              ),
            ),
            child: Text('Report ${person.firstName}'),
          ),
        ),
      ],
    ),
  );
}

/// Date proposal with answers, used in chats and lists.
class DateCard extends StatelessWidget {
  const DateCard(this.plan, {super.key, required this.person});

  final DatePlan plan;
  final Profile person;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final isOff =
        plan.status == DateStatus.cancelled ||
        plan.status == DateStatus.declined;
    final dates = context.read<DatesCubit>();
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: AppCard(
        onTap: () => context.push<void>(DatePage(id: plan.id)),
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 14,
              children: [
                _CalendarLeaf(plan.at, isOff: isOff),
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        plan.idea,
                        style: context.text.titleMedium?.copyWith(
                          decoration: isOff ? TextDecoration.lineThrough : null,
                        ),
                      ),
                      Text(
                        '${Fmt.time(plan.at)}, ${plan.place}',
                        style: context.text.bodySmall?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        plan.canAnswer(now)
                            ? '${person.firstName} asks you out'
                            : plan.isOver(now) &&
                                  plan.status == DateStatus.accepted
                            ? 'How was it?'
                            : plan.status.label,
                        style: context.text.labelLarge?.copyWith(
                          color: isOff
                              ? context.colors.onSurfaceVariant
                              : context.colors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (plan.canAnswer(now)) ...[
              const SizedBox(height: 12),
              Row(
                spacing: 10,
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => dates.answer(plan.id, isAccepted: false),
                      child: const Text('Not this time'),
                    ),
                  ),
                  Expanded(
                    child: FilledButton(
                      onPressed: () => dates.answer(plan.id, isAccepted: true),
                      child: const Text('Accept'),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CalendarLeaf extends StatelessWidget {
  const _CalendarLeaf(this.at, {required this.isOff});

  final DateTime at;
  final bool isOff;

  @override
  Widget build(BuildContext context) => Container(
    width: 58,
    padding: const EdgeInsets.symmetric(vertical: 9),
    decoration: BoxDecoration(
      color: isOff
          ? context.colors.outlineVariant
          : context.colors.primary.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(18),
    ),
    child: Column(
      children: [
        Text(
          Fmt.pattern('EEE', at),
          style: context.text.labelMedium?.copyWith(
            color: isOff ? null : context.colors.primary,
          ),
        ),
        Text('${at.day}', style: context.text.titleLarge),
        Text(Fmt.pattern('MMM', at), style: context.text.labelSmall),
      ],
    ),
  );
}
