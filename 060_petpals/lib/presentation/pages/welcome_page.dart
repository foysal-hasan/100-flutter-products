import 'package:petpals/core/core.dart';

import '../pet_scope.dart';
import '../widgets/pet_portrait.dart';
import '../widgets/task_tile.dart';
import 'care_page.dart';

/// Shown once, right after an adoption.
class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key, required this.petId});

  final String petId;

  @override
  Widget build(BuildContext context) {
    final view = context.watchPets();
    final pet = view.pet(petId);
    if (pet == null) return const Scaffold();
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.8, end: 1),
            duration: const Duration(milliseconds: 700),
            curve: Curves.elasticOut,
            builder: (_, scale, child) =>
                Transform.scale(scale: scale, child: child),
            child: SizedBox(
              height: 220,
              child: PetPortrait(pet: pet, radius: 40),
            ),
          ),
          const SizedBox(height: Gap.xl),
          Text(
            'Welcome home, ${pet.name}',
            textAlign: TextAlign.center,
            style: context.text.headlineMedium,
          ),
          const SizedBox(height: Gap.sm),
          Text(
            'The first days are big for a small heart. Keep it quiet, and tick these off when you are ready.',
            textAlign: TextAlign.center,
            style: context.text.bodyLarge?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: Gap.xl),
          for (final t in view.tasksOf(petId)) TaskTile(task: t),
          const SizedBox(height: Gap.lg),
          FilledButton(
            onPressed: () => Navigator.of(context).pushReplacement(
              MaterialPageRoute<void>(builder: (_) => CarePage(petId: petId)),
            ),
            child: const Text('Open the care plan'),
          ),
        ],
      ),
    );
  }
}
