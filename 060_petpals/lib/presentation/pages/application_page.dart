import 'package:petpals/core/core.dart';

import '../../domain/application.dart';
import '../../domain/pet.dart';
import '../../domain/pet_view.dart';
import '../pet_actions.dart';
import '../pet_scope.dart';
import '../widgets/pet_portrait.dart';
import '../widgets/visit_picker.dart';
import 'care_page.dart';
import 'shelter_page.dart';
import 'welcome_page.dart';

/// One application from sending to moving in.
class ApplicationPage extends StatelessWidget {
  const ApplicationPage({super.key, required this.applicationId});

  final String applicationId;

  @override
  Widget build(BuildContext context) {
    final view = context.watchPets();
    final application = view.applications
        .where((a) => a.id == applicationId)
        .firstOrNull;
    final pet = view.pet(application?.petId);
    if (application == null || pet == null) return const Scaffold();
    final now = DateTime.now();
    final stage = application.stage(now);
    final shelter = view.shelter(pet.shelterId);
    return Scaffold(
      appBar: AppBar(
        title: Text(pet.name),
        actions: [
          if (stage.isOpen)
            TextButton(
              onPressed: () => context.withdraw(application, pet),
              child: const Text('Withdraw'),
            ),
          const SizedBox(width: Gap.sm),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          Row(
            children: [
              SizedBox.square(
                dimension: 112,
                child: PetPortrait(pet: pet, radius: 28),
              ),
              const SizedBox(width: Gap.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(stage.label, style: context.text.headlineSmall),
                    const SizedBox(height: 4),
                    Text(stage.hint, style: context.text.bodyLarge),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: Gap.xl),
          _StageAction(
            application: application,
            pet: pet,
            view: view,
            stage: stage,
            now: now,
          ),
          if (stage != ApplicationStage.withdrawn) ...[
            const SectionHeader('Progress'),
            _Timeline(application: application, stage: stage),
          ],
          const SectionHeader('What you wrote'),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(application.reason, style: context.text.bodyLarge),
                const SizedBox(height: Gap.md),
                Text(
                  '${application.applicant}, ${application.phone}\n${application.home}',
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (shelter != null) ...[
            const SizedBox(height: Gap.md),
            OutlinedButton(
              onPressed: () =>
                  context.push<void>(ShelterPage(shelterId: shelter.id)),
              child: Text('About ${shelter.name}'),
            ),
          ],
        ],
      ),
    );
  }
}

/// What the user can do in the current stage.
class _StageAction extends StatelessWidget {
  const _StageAction({
    required this.application,
    required this.pet,
    required this.view,
    required this.stage,
    required this.now,
  });

  final AdoptionApplication application;
  final Pet pet;
  final PetView view;
  final ApplicationStage stage;
  final DateTime now;

  Future<void> _pickVisit(BuildContext context) async {
    final cubit = context.read<CollectionCubit<AdoptionApplication>>();
    final slot = await context.sheet<DateTime>(
      (_) => VisitPicker(
        slots: visitSlots(
          now,
          taken: [
            for (final a in view.applications)
              if (a.id != application.id && a.closedAt == null) ?a.visitAt,
          ],
        ),
        current: application.visitAt,
      ),
    );
    if (slot == null || !context.mounted) return;
    cubit.update(application.copyWith(visitAt: () => slot));
    context.toast('See you ${Fmt.weekday(slot)} at ${Fmt.time(slot)}');
  }

  void _bringHome(BuildContext context) {
    context.bringHome(application, pet);
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => WelcomePage(petId: pet.id)),
    );
  }

  @override
  Widget build(BuildContext context) => switch (stage) {
    ApplicationStage.visitOffered => FilledButton.icon(
      onPressed: () => _pickVisit(context),
      icon: const Icon(Icons.event_rounded),
      label: const Text('Choose a visit time'),
    ),
    ApplicationStage.visitBooked => AppCard(
      color: context.colors.tertiary.withValues(alpha: 0.12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${Fmt.pattern('EEEE, d MMMM', application.visitAt!)} at ${Fmt.time(application.visitAt!)}',
            style: context.text.titleLarge,
          ),
          Text(view.shelter(pet.shelterId)?.address ?? ''),
          const SizedBox(height: Gap.md),
          Text(
            canChangeVisit(application, now)
                ? 'You can move the visit until two hours before.'
                : 'It is too late to move the visit. Please call the shelter.',
            style: context.text.bodySmall,
          ),
          if (canChangeVisit(application, now))
            TextButton(
              style: TextButton.styleFrom(padding: EdgeInsets.zero),
              onPressed: () => _pickVisit(context),
              child: const Text('Choose another time'),
            ),
        ],
      ),
    ),
    ApplicationStage.approved => FilledButton.icon(
      onPressed: () => _bringHome(context),
      icon: const Icon(Icons.home_rounded),
      label: Text('Bring ${pet.name} home'),
    ),
    ApplicationStage.adopted => FilledButton(
      onPressed: () => context.push<void>(CarePage(petId: pet.id)),
      child: Text('Open care plan for ${pet.name}'),
    ),
    _ => const SizedBox.shrink(),
  };
}

class _Timeline extends StatelessWidget {
  const _Timeline({required this.application, required this.stage});

  final AdoptionApplication application;
  final ApplicationStage stage;

  @override
  Widget build(BuildContext context) {
    final steps = [
      ('Application sent', Fmt.weekday(application.sentAt), true),
      (
        'Shelter reviewed it',
        stage.index >= 1
            ? Fmt.weekday(application.sentAt.add(reviewTime))
            : 'Usually within a day',
        stage.index >= 1,
      ),
      (
        'Visit',
        application.visitAt == null
            ? 'You choose the time'
            : Fmt.weekday(application.visitAt!),
        stage.index >= 3,
      ),
      (
        'Home',
        application.isAdopted ? Fmt.weekday(application.closedAt!) : 'Soon',
        application.isAdopted,
      ),
    ];
    return AppCard(
      child: Column(
        spacing: 14,
        children: [
          for (final (title, date, isDone) in steps)
            Row(
              children: [
                Icon(
                  isDone
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked_rounded,
                  color: isDone
                      ? context.colors.tertiary
                      : context.colors.outlineVariant,
                ),
                const SizedBox(width: Gap.md),
                Expanded(child: Text(title, style: context.text.titleSmall)),
                Text(
                  date,
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
