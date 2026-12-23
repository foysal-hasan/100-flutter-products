import 'package:petpals/core/core.dart';

import '../../domain/pet.dart';
import '../pet_actions.dart';
import '../pet_scope.dart';
import '../widgets/pet_portrait.dart';
import 'pet_page.dart';

class ShelterPage extends StatelessWidget {
  const ShelterPage({super.key, required this.shelterId});

  final String shelterId;

  @override
  Widget build(BuildContext context) {
    final view = context.watchPets();
    final shelter = view.shelter(shelterId);
    if (shelter == null) return const Scaffold();
    final now = DateTime.now();
    final pets =
        view.pets.where((p) => !p.owned && p.shelterId == shelterId).toList()
          ..sort((a, b) => (a.since ?? now).compareTo(b.since ?? now));
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        children: [
          Text(shelter.name, style: context.text.headlineMedium),
          const SizedBox(height: Gap.md),
          Text(
            shelter.about,
            style: context.text.bodyLarge?.copyWith(height: 1.55),
          ),
          const SizedBox(height: Gap.lg),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.place_outlined),
                  title: Text(shelter.address),
                  subtitle: Text(
                    '${shelter.distanceKm.toStringAsFixed(1)} km away',
                  ),
                  trailing: const Icon(Icons.copy_rounded, size: 20),
                  onTap: () =>
                      context.copyText(shelter.address, 'Address copied'),
                ),
                const Divider(indent: 16),
                ListTile(
                  leading: const Icon(Icons.call_outlined),
                  title: Text(shelter.phone),
                  trailing: const Icon(Icons.copy_rounded, size: 20),
                  onTap: () => context.copyText(shelter.phone, 'Number copied'),
                ),
                const Divider(indent: 16),
                ListTile(
                  leading: const Icon(Icons.schedule_rounded),
                  title: Text(shelter.hours),
                ),
              ],
            ),
          ),
          SectionHeader('${pets.length} waiting here'),
          for (final p in pets)
            Padding(
              padding: const EdgeInsets.only(bottom: Gap.md),
              child: AppCard(
                padding: const EdgeInsets.all(10),
                onTap: () => context.push<void>(PetPage(petId: p.id)),
                child: Row(
                  children: [
                    SizedBox.square(dimension: 72, child: PetPortrait(pet: p)),
                    const SizedBox(width: Gap.lg),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(p.name, style: context.text.titleMedium),
                          Text('${p.breed}, ${ageLabel(p.born, now)}'),
                          if (p.since != null)
                            Text(
                              'Here for ${now.difference(p.since!).inDays} days',
                              style: context.text.bodySmall?.copyWith(
                                color: context.colors.onSurfaceVariant,
                              ),
                            ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
