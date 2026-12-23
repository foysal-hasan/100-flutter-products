import 'package:petpals/core/core.dart';

import '../../domain/home_match.dart';
import '../../domain/pet.dart';
import '../pet_scope.dart';
import '../widgets/match_badge.dart';
import '../widgets/pet_portrait.dart';
import 'pet_page.dart';

/// Up to three favourites side by side.
class ComparePage extends StatelessWidget {
  const ComparePage({super.key});

  @override
  Widget build(BuildContext context) {
    final view = context.watchPets();
    final now = DateTime.now();
    final pets = sortPets(
      view.pets.where((p) => p.favourite && !p.owned),
      PetSort.match,
      view.home,
      view.distanceOf,
    ).take(3).toList();
    String yesNo(bool value) => value ? 'Yes' : 'No';
    final rows = <(String, String Function(Pet p))>[
      ('Fit', (p) => matchHome(p, view.home).label),
      ('Age', (p) => ageLabel(p.born, now)),
      ('Size', (p) => p.size.label),
      ('Energy', (p) => p.energy.label),
      ('Children', (p) => yesNo(p.goodWithKids)),
      ('Dogs', (p) => yesNo(p.goodWithDogs)),
      ('Cats', (p) => yesNo(p.goodWithCats)),
      ('Garden', (p) => p.needsGarden ? 'Wanted' : 'Not needed'),
      ('Alone', (p) => '${p.maxHoursAlone} hours'),
      ('Fee', (p) => '\$${p.fee}'),
      ('Distance', (p) => '${view.distanceOf(p).toStringAsFixed(1)} km'),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Compare')),
      body: pets.length < 2
          ? const EmptyState(
              icon: Icons.compare_arrows_rounded,
              title: 'Pick two favourites',
              message: 'Tap the heart on pets you like, then compare them.',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              children: [
                Row(
                  spacing: 10,
                  children: [
                    for (final p in pets)
                      Expanded(
                        child: InkWell(
                          onTap: () => context.push<void>(PetPage(petId: p.id)),
                          child: Column(
                            children: [
                              AspectRatio(
                                aspectRatio: 0.92,
                                child: PetPortrait(pet: p),
                              ),
                              const SizedBox(height: Gap.sm),
                              Text(
                                p.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.text.titleMedium,
                              ),
                              const SizedBox(height: 4),
                              MatchBadge(matchHome(p, view.home)),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: Gap.lg),
                for (final (i, (label, valueOf)) in rows.indexed)
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: i.isEven
                          ? context.colors.primary.withValues(alpha: 0.06)
                          : null,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      children: [
                        Text(
                          label,
                          style: context.text.labelSmall?.copyWith(
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            for (final p in pets)
                              Expanded(
                                child: Text(
                                  valueOf(p),
                                  textAlign: TextAlign.center,
                                  style: context.text.titleSmall,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }
}
