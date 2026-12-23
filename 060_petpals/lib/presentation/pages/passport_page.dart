import 'package:petpals/core/core.dart';

import '../../domain/care.dart';
import '../../domain/pet.dart';
import '../pet_actions.dart';
import '../pet_scope.dart';
import '../widgets/pet_portrait.dart';
import 'edit_pet_page.dart';

/// The facts a sitter, vet or border officer asks for.
class PassportPage extends StatelessWidget {
  const PassportPage({super.key, required this.petId});

  final String petId;

  @override
  Widget build(BuildContext context) {
    final view = context.watchPets();
    final pet = view.pet(petId);
    if (pet == null) return const Scaffold();
    final now = DateTime.now();
    final records = view.recordsOf(petId);
    final vaccines = records.where((r) => r.type == CareType.vaccine).toList();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pet passport'),
        actions: [
          IconButton(
            tooltip: 'Edit details',
            onPressed: () => context.push<void>(EditPetPage(editing: pet)),
            icon: const Icon(Icons.edit_outlined),
          ),
          const SizedBox(width: Gap.sm),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          _IdCard(pet: pet, owner: context.myName),
          const SectionHeader('Vaccines'),
          if (vaccines.isEmpty) const Text('No vaccines recorded.'),
          for (final v in vaccines)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(v.title, style: context.text.titleMedium),
                        Text('Given ${Fmt.date(v.date)}'),
                      ],
                    ),
                  ),
                  if (v.validUntil case final until?)
                    until.isBefore(now)
                        ? Pill(
                            'Expired ${Fmt.dayMonth(until)}',
                            color: context.colors.error,
                          )
                        : Pill(
                            'Until ${Fmt.date(until)}',
                            icon: Icons.verified_rounded,
                            color: context.colors.tertiary,
                          ),
                ],
              ),
            ),
          const SizedBox(height: Gap.xl),
          FilledButton.icon(
            onPressed: () => context.copyText(
              passportText(pet, records, now),
              'Passport copied',
            ),
            icon: const Icon(Icons.copy_rounded),
            label: const Text('Copy for a sitter'),
          ),
        ],
      ),
    );
  }
}

class _IdCard extends StatelessWidget {
  const _IdCard({required this.pet, required this.owner});

  final Pet pet;
  final String owner;

  @override
  Widget build(BuildContext context) {
    const ink = Colors.white;
    final rows = [
      ('Born', Fmt.date(pet.born)),
      ('Person', owner),
      ('Microchip', pet.chip.isEmpty ? 'Not entered' : pet.chip),
      ('Allergies', pet.allergies.isEmpty ? 'None known' : pet.allergies),
      ('Vet', pet.vet.isEmpty ? 'Not entered' : pet.vet),
    ];
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0F766E), Color(0xFF134E4A)],
        ),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        children: [
          Row(
            children: [
              SizedBox.square(
                dimension: 92,
                child: PetPortrait(pet: pet, radius: 24),
              ),
              const SizedBox(width: Gap.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      pet.name,
                      style: context.text.headlineMedium?.copyWith(color: ink),
                    ),
                    Text(
                      '${pet.breed}\n${pet.species.label}, ${ageLabel(pet.born, DateTime.now())}',
                      style: context.text.bodyMedium?.copyWith(color: ink),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: Gap.lg),
          for (final (label, value) in rows)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 92,
                    child: Text(
                      label,
                      style: context.text.bodyMedium?.copyWith(
                        color: ink.withValues(alpha: 0.75),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      value,
                      style: context.text.titleSmall?.copyWith(color: ink),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
