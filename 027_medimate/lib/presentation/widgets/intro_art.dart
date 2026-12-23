import 'package:medimate/core/core.dart';

import '../../domain/medication.dart';
import 'pill_art.dart';

/// Morning doses as they appear in the app.
class IntroDosesArt extends StatelessWidget {
  const IntroDosesArt({super.key});

  static const _doses = [
    ('Thyrolin', '07:00', MedForm.tablet, 0xFFF4A3B5, true),
    ('Omelia', '07:30', MedForm.capsule, 0xFF8B5CF6, true),
    ('Vitamin D3', '09:00', MedForm.capsule, 0xFFF5B83D, true),
    ('Airova', '15:30', MedForm.inhaler, 0xFF3B82F6, false),
    ('Lumidrops', '18:00', MedForm.drops, 0xFF38BDF8, false),
  ];

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(22),
    decoration: BoxDecoration(
      color: context.colors.primary.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(28),
    ),
    child: FittedBox(
      child: SizedBox(
        width: 260,
        child: Column(
          spacing: 12,
          children: [
            for (final (name, time, form, color, taken) in _doses)
              AppCard(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    PillArt(form: form, color: color),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(name, style: context.text.titleMedium),
                          Text(time, style: context.text.bodySmall),
                        ],
                      ),
                    ),
                    Icon(
                      taken
                          ? Icons.check_circle_rounded
                          : Icons.circle_outlined,
                      size: 32,
                      color: taken
                          ? const Color(0xFF16A34A)
                          : context.colors.outlineVariant,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

/// Row of every drawn form, used above the sign-in form.
class AuthArt extends StatelessWidget {
  const AuthArt({super.key});

  static const _colors = [
    0xFFF4A3B5,
    0xFF8B5CF6,
    0xFFF5B83D,
    0xFF38BDF8,
    0xFF3B82F6,
    0xFF22B8A6,
  ];

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: context.colors.primary.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(24),
    ),
    child: FittedBox(
      child: Column(
        spacing: 14,
        children: [
          for (final row in const [0, 3])
            Row(
              spacing: 14,
              children: [
                for (var i = row; i < row + 3; i++)
                  PillArt(form: MedForm.values[i], color: _colors[i], size: 64),
              ],
            ),
        ],
      ),
    ),
  );
}
