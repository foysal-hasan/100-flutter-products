import 'package:currencygo/core/core.dart';

import 'bits.dart';

class _Card extends StatelessWidget {
  const _Card({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Center(
    child: SizedBox(
      width: 320,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(mainAxisSize: MainAxisSize.min, children: children),
        ),
      ),
    ),
  );
}

/// A small converter showing one price in three currencies.
class ConvertArtwork extends StatelessWidget {
  const ConvertArtwork({super.key});

  @override
  Widget build(BuildContext context) => _Card(
    children: [
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: const Color(0xFF064E3B),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          '¥2,900',
          textAlign: TextAlign.right,
          style: context.text.displaySmall?.copyWith(color: Colors.white),
        ),
      ),
      const SizedBox(height: 10),
      for (final (code, value) in const [
        ('US Dollar', r'$19.40'),
        ('Euro', '€17.85'),
        ('British Pound', '£15.32'),
      ])
        InfoRow(code, value, strong: true),
    ],
  );
}

/// Three ways to pay with bars for their fees.
class FeeArtwork extends StatelessWidget {
  const FeeArtwork({super.key});

  @override
  Widget build(BuildContext context) => _Card(
    children: [
      for (final (label, fee, ratio, color) in const [
        ('Nomad debit', r'$0.40', 0.05, Color(0xFF059669)),
        ('Everyday credit', r'$3.00', 0.3, Color(0xFFF59E0B)),
        ('Airport desk', r'$14.50', 1.0, Color(0xFFDC2626)),
      ])
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            children: [
              InfoRow(label, fee, strong: true),
              LinearProgressIndicator(
                value: ratio,
                minHeight: 8,
                color: color,
                backgroundColor: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
            ],
          ),
        ),
    ],
  );
}

/// The daily allowance ring.
class BudgetArtwork extends StatelessWidget {
  const BudgetArtwork({super.key});

  @override
  Widget build(BuildContext context) => _Card(
    children: [
      ProgressRing(
        value: 0.62,
        size: 170,
        thickness: 16,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(r'$84', style: context.text.displaySmall),
            Text('left today', style: context.text.bodyMedium),
          ],
        ),
      ),
      const SizedBox(height: 16),
      const Pill('Day 6 of 12 in Japan', icon: Icons.luggage_rounded),
    ],
  );
}
