import 'package:petpals/core/core.dart';

import '../../domain/application.dart';
import '../../domain/pet.dart';
import '../pet_scope.dart';
import '../widgets/pet_portrait.dart';
import 'application_page.dart';

class ApplicationsPage extends StatelessWidget {
  const ApplicationsPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Applications')),
    body: CollectionView<AdoptionApplication>(
      empty: EmptyState(
        icon: Icons.assignment_rounded,
        title: 'No applications',
        message: 'Find a pet you would love to bring home.',
        actionLabel: 'Browse pets',
        onAction: () => AppShell.goTo(context, 0),
      ),
      builder: (context, items) {
        final now = DateTime.now();
        final view = context.watchPets();
        final sorted = items.toList()
          ..sort((a, b) => b.sentAt.compareTo(a.sentAt));
        final open = sorted.where((a) => a.stage(now).isOpen).toList();
        final closed = sorted.where((a) => !a.stage(now).isOpen).toList();
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
          children: [
            SectionHeader('Open (${open.length} of $maxOpenApplications)'),
            if (open.isEmpty)
              const Text('You can apply for two pets at the same time.'),
            for (final a in open)
              if (view.pet(a.petId) case final pet?)
                _ApplicationCard(application: a, pet: pet, now: now),
            if (closed.isNotEmpty) const SectionHeader('Closed'),
            for (final a in closed)
              if (view.pet(a.petId) case final pet?)
                _ApplicationCard(application: a, pet: pet, now: now),
          ],
        );
      },
    ),
  );
}

class _ApplicationCard extends StatelessWidget {
  const _ApplicationCard({
    required this.application,
    required this.pet,
    required this.now,
  });

  final AdoptionApplication application;
  final Pet pet;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final stage = application.stage(now);
    final needsUser =
        stage == ApplicationStage.visitOffered ||
        stage == ApplicationStage.approved;
    return Padding(
      padding: const EdgeInsets.only(bottom: Gap.md),
      child: AppCard(
        padding: const EdgeInsets.all(12),
        onTap: () =>
            context.push<void>(ApplicationPage(applicationId: application.id)),
        child: Row(
          children: [
            SizedBox.square(dimension: 84, child: PetPortrait(pet: pet)),
            const SizedBox(width: Gap.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(pet.name, style: context.text.titleLarge),
                  Text(
                    'Sent ${Fmt.dayMonth(application.sentAt)}',
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: Gap.sm),
                  if (stage.isOpen)
                    Row(
                      spacing: 4,
                      children: [
                        for (var i = 0; i < 4; i++)
                          Expanded(
                            child: Container(
                              height: 6,
                              decoration: BoxDecoration(
                                color: i <= stage.index
                                    ? context.colors.primary
                                    : context.colors.outlineVariant,
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                          ),
                      ],
                    ),
                  const SizedBox(height: 6),
                  Text(
                    stage.label,
                    style: context.text.titleSmall?.copyWith(
                      color: needsUser ? context.colors.primary : null,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              needsUser
                  ? Icons.priority_high_rounded
                  : Icons.chevron_right_rounded,
              color: needsUser ? context.colors.primary : null,
            ),
          ],
        ),
      ),
    );
  }
}
