import 'package:petpals/core/core.dart';

import '../../domain/care.dart';
import '../../domain/pet.dart';
import '../../domain/pet_view.dart';
import '../pet_scope.dart';
import '../widgets/pet_portrait.dart';
import '../widgets/task_tile.dart';
import 'care_page.dart';
import 'edit_pet_page.dart';
import 'expenses_page.dart';
import 'settings_page.dart';

class MyPetsPage extends StatelessWidget {
  const MyPetsPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('My pets'),
      actions: [
        IconButton(
          tooltip: 'Expenses',
          onPressed: () => context.push<void>(const ExpensesPage()),
          icon: const Icon(Icons.savings_outlined),
        ),
        IconButton(
          tooltip: 'Settings',
          onPressed: () => context.push<void>(const PetSettingsPage()),
          icon: const Icon(Icons.settings_outlined),
        ),
        const SizedBox(width: Gap.sm),
      ],
    ),
    body: CollectionView<Pet>(
      builder: (context, _) {
        final view = context.watchPets();
        final now = DateTime.now();
        final family = view.family;
        if (family.isEmpty) {
          return EmptyState(
            icon: Icons.pets_rounded,
            title: 'No pets yet',
            message: 'Add a pet to plan its care, or adopt one.',
            actionLabel: 'Add a pet',
            onAction: () => context.push<void>(const EditPetPage()),
          );
        }
        final groups = <DueGroup, List<CareTask>>{};
        for (final t in view.tasksOf()) {
          (groups[DueGroup.of(t.due, now)] ??= []).add(t);
        }
        return ListView(
          padding: const EdgeInsets.only(top: 4, bottom: 32),
          children: [
            SizedBox(
              height: 228,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  for (final p in family)
                    Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: _FamilyCard(pet: p, view: view, now: now),
                    ),
                  const _AddCard(),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (groups.isEmpty) ...[
                    const SectionHeader('Care'),
                    const Text('Nothing planned. Open a pet to add reminders.'),
                  ],
                  for (final group in DueGroup.values)
                    if (groups[group] case final tasks?) ...[
                      SectionHeader(group.label),
                      for (final t in tasks)
                        TaskTile(
                          key: ValueKey('${t.id}_${t.due}'),
                          task: t,
                          pet: view.pet(t.petId),
                        ),
                    ],
                ],
              ),
            ),
          ],
        );
      },
    ),
  );
}

class _FamilyCard extends StatelessWidget {
  const _FamilyCard({required this.pet, required this.view, required this.now});

  final Pet pet;
  final PetView view;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final overdue = view
        .tasksOf(pet.id)
        .where((t) => DueGroup.of(t.due, now) == DueGroup.overdue)
        .length;
    final isLost = view.activeAlertFor(pet.id) != null;
    return SizedBox(
      width: 164,
      child: AppCard(
        padding: const EdgeInsets.all(8),
        onTap: () => context.push<void>(CarePage(petId: pet.id)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: SizedBox(
                width: double.infinity,
                child: PetPortrait(pet: pet),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    pet.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleLarge,
                  ),
                  Text(
                    isLost
                        ? 'Reported missing'
                        : overdue > 0
                        ? '$overdue overdue'
                        : '${pet.breed}, ${ageLabel(pet.born, now)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodySmall?.copyWith(
                      color: isLost || overdue > 0
                          ? context.colors.error
                          : context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddCard extends StatelessWidget {
  const _AddCard();

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 116,
    child: AppCard(
      color: context.colors.primary.withValues(alpha: 0.08),
      onTap: () => context.push<void>(const EditPetPage()),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.add_rounded, size: 34, color: context.colors.primary),
            const SizedBox(height: Gap.sm),
            Text('Add a pet', style: context.text.titleSmall),
          ],
        ),
      ),
    ),
  );
}
