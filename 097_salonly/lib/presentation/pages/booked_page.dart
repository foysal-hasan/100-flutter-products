import 'package:salonly/core/core.dart';

import '../../domain/catalogue.dart';
import '../salon.dart';
import '../widgets/petal_art.dart';
import '../widgets/visit_card.dart';

/// Shown once a booking is saved.
class BookedPage extends StatelessWidget {
  const BookedPage({super.key, required this.visitId});

  final String visitId;

  @override
  Widget build(BuildContext context) {
    final salon = Salon.watch(context);
    final visit = salon.visits.where((v) => v.id == visitId).firstOrNull;
    final care = visit == null ? null : salon.service(visit.serviceId);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            SizedBox(
              height: 190,
              child: PetalArt(
                color: context.colors.primary,
                seed: 9,
                radius: 28,
                icon: Icons.check_circle_outline_rounded,
                iconSize: 76,
              ),
            ),
            const SizedBox(height: Gap.xl),
            Text(
              visit == null || visit.clientId == meId
                  ? 'See you soon'
                  : 'Booked for ${salon.clientName(visit.clientId)}',
              textAlign: TextAlign.center,
              style: context.text.headlineMedium,
            ),
            const SizedBox(height: Gap.sm),
            Text(
              'Come five minutes early. Tea and quiet are on us.',
              textAlign: TextAlign.center,
              style: context.text.bodyLarge,
            ),
            const SizedBox(height: Gap.xl),
            if (visit != null) VisitCard(visit),
            if (care != null && care.aftercare.isNotEmpty) ...[
              const SectionHeader('Good to know'),
              Text(care.aftercare, style: context.text.bodyLarge),
            ],
            const SizedBox(height: Gap.xl),
            FilledButton(
              onPressed: () => context.pop<void>(),
              child: const Text('Done'),
            ),
          ],
        ),
      ),
    );
  }
}
