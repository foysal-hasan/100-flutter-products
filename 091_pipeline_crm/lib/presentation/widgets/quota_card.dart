import 'package:pipeline_crm/core/core.dart';

import '../../domain/deal.dart';
import '../../domain/team.dart';
import '../cubits/preferences_cubit.dart';

/// Quarter progress of the signed-in user, or of the team for managers.
class QuotaCard extends StatelessWidget {
  const QuotaCard({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final isTeam = context.access.isManager;
    final results = leaderboard(
      context.watch<CollectionCubit<Member>>().items,
      context.watch<CollectionCubit<Deal>>().items,
      now,
    ).where((r) => isTeam || r.member.id == currentMemberId);
    double sum(double Function(MemberResult) of) =>
        results.fold(0, (total, r) => total + of(r));
    final won = sum((r) => r.won);
    final target = sum((r) => r.member.target);
    final weighted = sum((r) => r.weighted);
    final share = target <= 0 ? 0.0 : won / target;
    final gap = (target - won).clamp(0.0, double.infinity);
    final quarter = (now.month - 1) ~/ 3 + 1;
    final onDark = Colors.white.withValues(alpha: 0.78);
    return Material(
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      color: Colors.transparent,
      child: Ink(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF312E81), Color(0xFF4F46E5)],
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Q$quarter ${isTeam ? 'team' : 'personal'} target',
                        style: context.text.labelLarge?.copyWith(color: onDark),
                      ),
                    ),
                    Icon(Icons.chevron_right_rounded, color: onDark),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          context.money(won),
                          style: context.text.displaySmall?.copyWith(
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'of ${context.money(target)}',
                      style: context.text.bodyMedium?.copyWith(color: onDark),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                LinearProgressIndicator(
                  value: share.clamp(0.0, 1.0),
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(4),
                  color: const Color(0xFFFBBF24),
                  backgroundColor: Colors.white.withValues(alpha: 0.2),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    _Figure('Reached', Fmt.percent(share)),
                    _Figure('To go', context.money(gap)),
                    _Figure('Weighted pipeline', context.money(weighted)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          maxLines: 1,
          style: context.text.titleMedium?.copyWith(color: Colors.white),
        ),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.text.labelSmall?.copyWith(
            color: Colors.white.withValues(alpha: 0.78),
          ),
        ),
      ],
    ),
  );
}
