import 'package:stayza/core/core.dart';

import '../../domain/listing.dart';
import 'home_art.dart';

Listing _model(String id, String type, int color) => Listing(
  id: id,
  title: '',
  city: '',
  type: type,
  host: '',
  nightly: 0,
  cleaningFee: 0,
  guests: 1,
  bedrooms: 1,
  amenities: const [],
  color: color,
);

/// Onboarding: a lit cabin with a floating key card.
class ArrivalArtwork extends StatelessWidget {
  const ArrivalArtwork({super.key});

  @override
  Widget build(BuildContext context) => HomeArt(
    _model('1', 'Cabin', 0xFFE11D48),
    radius: 28,
    child: Align(
      alignment: const Alignment(0, -0.72),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: AppCard(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                backgroundColor: context.colors.primary,
                child: Icon(Icons.key_rounded, color: context.colors.onPrimary),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Door code 4 8 2 1', style: context.text.titleMedium),
                  Text('Check-in from 15:00', style: context.text.bodySmall),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Onboarding: three kinds of homes.
class VarietyArtwork extends StatelessWidget {
  const VarietyArtwork({super.key});

  @override
  Widget build(BuildContext context) => Column(
    spacing: 10,
    children: [
      Expanded(child: HomeArt(_model('3', 'Villa', 0xFF0284C7), radius: 24)),
      Expanded(
        child: Row(
          spacing: 10,
          children: [
            Expanded(
              child: HomeArt(_model('8', 'Loft', 0xFF9F1239), radius: 24),
            ),
            Expanded(
              child: HomeArt(_model('5', 'Studio', 0xFF7C3AED), radius: 24),
            ),
          ],
        ),
      ),
    ],
  );
}

class DoorstepArtwork extends StatelessWidget {
  const DoorstepArtwork({super.key});

  @override
  Widget build(BuildContext context) =>
      HomeArt(_model('9', 'Studio', 0xFFE11D48), radius: 26);
}
