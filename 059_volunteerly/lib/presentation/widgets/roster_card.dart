import 'package:volunteerly/core/core.dart';

import '../../domain/field.dart';
import '../../domain/opportunity.dart';
import '../../domain/people.dart';
import '../field_scope.dart';
import '../pages/member_page.dart';

/// People signed up for a shift the user organises. After the shift the
/// organiser records who came.
class RosterCard extends StatelessWidget {
  const RosterCard({super.key, required this.shift, required this.field});

  final Shift shift;
  final Field field;

  @override
  Widget build(BuildContext context) {
    final roster = field.rosterOf(shift.id);
    final isOver = shift.end.isBefore(DateTime.now());
    final came = roster.where((s) => s.attended ?? false).length;
    final open = roster.where((s) => s.attended == null).length;
    if (roster.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        padding: const EdgeInsets.fromLTRB(16, 14, 8, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isOver
                  ? open == 0
                        ? '${Fmt.weekday(shift.start)}: $came of ${roster.length} came'
                        : '${Fmt.weekday(shift.start)}: $open left to check'
                  : '${roster.length} signed up',
              style: context.text.titleSmall,
            ),
            for (final s in roster)
              _RosterRow(signup: s, field: field, isOver: isOver),
          ],
        ),
      ),
    );
  }
}

class _RosterRow extends StatelessWidget {
  const _RosterRow({
    required this.signup,
    required this.field,
    required this.isOver,
  });

  final Signup signup;
  final Field field;
  final bool isOver;

  void _mark(BuildContext context, {required bool attended}) =>
      context.read<CollectionCubit<Signup>>().update(
        signup.mark(attended: signup.attended == attended ? null : attended),
      );

  @override
  Widget build(BuildContext context) {
    final name = context.nameOf(field, signup.memberId);
    return Row(
      children: [
        Expanded(
          child: InkWell(
            onTap: () =>
                context.push<void>(MemberPage(memberId: signup.memberId)),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  Avatar(name, size: 32),
                  const SizedBox(width: Gap.md),
                  Expanded(child: Text(name, overflow: TextOverflow.ellipsis)),
                ],
              ),
            ),
          ),
        ),
        if (isOver) ...[
          IconButton(
            tooltip: '$name came',
            onPressed: () => _mark(context, attended: true),
            icon: Icon(
              signup.attended ?? false
                  ? Icons.check_circle_rounded
                  : Icons.check_circle_outline_rounded,
              color: signup.attended ?? false
                  ? context.colors.primary
                  : context.colors.onSurfaceVariant,
            ),
          ),
          IconButton(
            tooltip: '$name was missing',
            onPressed: () => _mark(context, attended: false),
            icon: Icon(
              signup.attended == false
                  ? Icons.cancel_rounded
                  : Icons.highlight_off_rounded,
              color: signup.attended == false
                  ? context.colors.error
                  : context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}
