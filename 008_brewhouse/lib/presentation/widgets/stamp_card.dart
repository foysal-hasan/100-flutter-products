import 'dart:math' as math;

import 'package:brewhouse/core/core.dart';

import '../../domain/loyalty.dart';
import '../formatting.dart';

class StampCard extends StatelessWidget {
  const StampCard({super.key, required this.balance, this.onTap});

  final int balance;
  final VoidCallback? onTap;

  static const _gold = Color(0xFFE8B873);

  @override
  Widget build(BuildContext context) {
    final filled = math.min(balance, Loyalty.stampsPerReward);
    final left = Loyalty.stampsPerReward - filled;
    final extra = balance - filled;
    return AppCard(
      color: const Color(0xFF3A271D),
      padding: const EdgeInsets.all(20),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            left == 0 ? 'Free drink unlocked' : '$left more for a free drink',
            style: context.text.titleLarge?.copyWith(color: Colors.white),
          ),
          Text(
            extra > 0
                ? 'And ${countLabel(extra, 'stamp')} towards the next one'
                : 'One stamp for every cup you pay for',
            style: context.text.bodySmall?.copyWith(color: Colors.white70),
          ),
          const SizedBox(height: Gap.lg),
          Row(
            spacing: 6,
            children: [
              for (var i = 0; i < Loyalty.stampsPerReward; i++)
                Expanded(
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: i < filled ? _gold : null,
                        border: Border.all(
                          color: i < filled ? _gold : Colors.white30,
                          width: 1.5,
                        ),
                      ),
                      child: Icon(
                        i == Loyalty.stampsPerReward - 1
                            ? Icons.redeem_rounded
                            : Icons.coffee_rounded,
                        size: 18,
                        color: i < filled
                            ? const Color(0xFF3A271D)
                            : Colors.white38,
                      ),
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
