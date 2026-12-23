import 'package:petpals/core/core.dart';

import '../../domain/pet.dart';
import 'pet_portrait.dart';

/// Four pets in a grid, or a row of three for the sign-in header.
class PetsArtwork extends StatelessWidget {
  const PetsArtwork({super.key, this.isRow = false});

  final bool isRow;

  static const _pets = [
    (Species.dog, Color(0xFFC77D3B), 1),
    (Species.cat, Color(0xFF6B7280), 6),
    (Species.rabbit, Color(0xFFB08968), 12),
    (Species.dog, Color(0xFF57534E), 18),
  ];

  Widget _face(int i) {
    final (species, color, seed) = _pets[i];
    return PetFace(
      species: species,
      color: color,
      seed: seed,
      label: species.label,
      radius: 26,
    );
  }

  @override
  Widget build(BuildContext context) => isRow
      ? Row(
          spacing: 10,
          children: [for (var i = 0; i < 3; i++) Expanded(child: _face(i))],
        )
      : Column(
          spacing: 12,
          children: [
            for (final (a, b) in const [(0, 1), (2, 3)])
              Expanded(
                child: Row(
                  spacing: 12,
                  children: [
                    Expanded(child: _face(a)),
                    Expanded(child: _face(b)),
                  ],
                ),
              ),
          ],
        );
}

/// A day of pet care as a short checklist.
class CareArtwork extends StatelessWidget {
  const CareArtwork({super.key});

  static const _rows = [
    ('Flea and tick tablet', 'Today', Icons.medication_rounded, true),
    (
      'Brush out the winter coat',
      'In 3 days',
      Icons.content_cut_rounded,
      false,
    ),
    ('Rabies booster', 'In 5 days', Icons.vaccines_rounded, false),
  ];

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(28),
    child: ColoredBox(
      color: context.colors.tertiary.withValues(alpha: 0.16),
      child: FittedBox(
        child: SizedBox(
          width: 342,
          height: 520,
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(
                  height: 170,
                  width: 190,
                  child: PetFace(
                    species: Species.dog,
                    color: Color(0xFFE08E45),
                    seed: 1,
                    hasCollar: true,
                    label: 'Dog with a collar',
                    radius: 40,
                  ),
                ),
                const SizedBox(height: 24),
                for (final (title, due, icon, isDone) in _rows)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: AppCard(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Icon(icon, color: context.colors.tertiary),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(title, style: context.text.titleSmall),
                                Text(due, style: context.text.bodySmall),
                              ],
                            ),
                          ),
                          Icon(
                            isDone
                                ? Icons.check_circle_rounded
                                : Icons.radio_button_unchecked_rounded,
                            color: isDone
                                ? context.colors.tertiary
                                : context.colors.outlineVariant,
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
