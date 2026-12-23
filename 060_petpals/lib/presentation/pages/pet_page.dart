import 'package:petpals/core/core.dart';

import '../../domain/application.dart';
import '../../domain/home_match.dart';
import '../../domain/pet.dart';
import '../pet_actions.dart';
import '../pet_scope.dart';
import '../widgets/match_badge.dart';
import '../widgets/pet_portrait.dart';
import 'application_page.dart';
import 'apply_page.dart';
import 'care_page.dart';
import 'home_page.dart';
import 'shelter_page.dart';

/// A pet that is looking for a home.
class PetPage extends StatelessWidget {
  const PetPage({super.key, required this.petId});

  final String petId;

  @override
  Widget build(BuildContext context) {
    final view = context.watchPets();
    final pet = view.pet(petId);
    if (pet == null) return const Scaffold();
    if (pet.owned) return CarePage(petId: petId);
    final now = DateTime.now();
    final shelter = view.shelter(pet.shelterId);
    final application = view.applicationFor(petId);
    final match = matchHome(pet, view.home);
    final waiting = pet.since == null ? 0 : now.difference(pet.since!).inDays;
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: pet.favourite ? 'Remove favourite' : 'Add favourite',
            onPressed: () => context.toggleFavourite(pet),
            icon: Icon(
              pet.favourite
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              color: const Color(0xFFE11D48),
            ),
          ),
          const SizedBox(width: Gap.sm),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: application != null
              ? OutlinedButton(
                  onPressed: () => context.push<void>(
                    ApplicationPage(applicationId: application.id),
                  ),
                  child: Text(
                    'Your application: ${application.stage(now).label}',
                  ),
                )
              : FilledButton(
                  onPressed: () {
                    final problem = applyProblem(
                      pet.id,
                      view.applications,
                      now,
                    );
                    problem != null
                        ? context.toast(problem)
                        : context.push<void>(ApplyPage(petId: pet.id));
                  },
                  child: Text('Apply for ${pet.name}'),
                ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        children: [
          SizedBox(height: 260, child: PetPortrait(pet: pet, radius: 36)),
          const SizedBox(height: Gap.lg),
          Row(
            children: [
              Expanded(
                child: Text(pet.name, style: context.text.headlineLarge),
              ),
              Text('\$${pet.fee}', style: context.text.headlineSmall),
            ],
          ),
          Text(
            '${pet.breed}, ${ageLabel(pet.born, now)}. Waiting for $waiting days.',
            style: context.text.bodyLarge?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: Gap.lg),
          _Traits(pet),
          const SizedBox(height: Gap.lg),
          Text(
            pet.about,
            style: context.text.bodyLarge?.copyWith(height: 1.55),
          ),
          const SizedBox(height: Gap.lg),
          view.home.isComplete
              ? _MatchCard(match: match, pet: pet)
              : OutlinedButton.icon(
                  onPressed: () => context.push<void>(const HomeProfilePage()),
                  icon: const Icon(Icons.home_work_rounded),
                  label: Text('Does ${pet.name} fit your home?'),
                ),
          if (shelter != null) ...[
            const SectionHeader('Lives at'),
            AppCard(
              onTap: () =>
                  context.push<void>(ShelterPage(shelterId: shelter.id)),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: context.colors.tertiary,
                    child: const Icon(Icons.home_filled, color: Colors.white),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(shelter.name, style: context.text.titleMedium),
                        Text(
                          '${shelter.distanceKm.toStringAsFixed(1)} km away',
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Traits extends StatelessWidget {
  const _Traits(this.pet);

  final Pet pet;

  @override
  Widget build(BuildContext context) {
    const yes = Color(0xFF0F766E);
    final no = context.colors.onSurfaceVariant;
    Pill trait(String good, String bad, {required bool isGood}) => Pill(
      isGood ? good : bad,
      icon: isGood ? Icons.check_rounded : Icons.close_rounded,
      color: isGood
          ? (Theme.of(context).brightness == Brightness.dark
                ? context.colors.tertiary
                : yes)
          : no,
    );
    return Wrap(
      spacing: Gap.sm,
      runSpacing: Gap.sm,
      children: [
        trait('Children', 'No children', isGood: pet.goodWithKids),
        trait('Dogs', 'No dogs', isGood: pet.goodWithDogs),
        trait('Cats', 'No cats', isGood: pet.goodWithCats),
        Pill('${pet.size.label} size', icon: Icons.straighten_rounded),
        Pill(pet.energy.label, icon: Icons.bolt_rounded),
        Pill(
          'Alone up to ${pet.maxHoursAlone} h',
          icon: Icons.schedule_rounded,
        ),
        if (pet.needsGarden)
          const Pill('Wants a garden', icon: Icons.yard_rounded),
        if (pet.specialNeeds.isNotEmpty)
          Pill(
            pet.specialNeeds,
            icon: Icons.medical_services_rounded,
            color: context.colors.error,
          ),
      ],
    );
  }
}

class _MatchCard extends StatelessWidget {
  const _MatchCard({required this.match, required this.pet});

  final HomeMatch match;
  final Pet pet;

  @override
  Widget build(BuildContext context) {
    final tone = matchColor(match);
    Widget line(IconData icon, Color color, String text) => Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: Gap.sm),
          Expanded(child: Text(text)),
        ],
      ),
    );
    return AppCard(
      onTap: () => context.push<void>(const HomeProfilePage()),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ProgressRing(
                value: match.score / 100,
                size: 60,
                thickness: 7,
                color: tone,
                child: Text('${match.score}', style: context.text.titleLarge),
              ),
              const SizedBox(width: Gap.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(match.label, style: context.text.titleLarge),
                    Text(
                      '${pet.name} and your home',
                      style: context.text.bodyMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: Gap.sm),
          for (final b in match.blockers)
            line(Icons.block_rounded, context.colors.error, b),
          for (final c in match.concerns)
            line(Icons.info_outline_rounded, const Color(0xFFB45309), c),
          for (final p in match.pros)
            line(Icons.check_rounded, context.colors.tertiary, p),
        ],
      ),
    );
  }
}
