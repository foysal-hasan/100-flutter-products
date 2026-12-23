import 'package:newswire/core/core.dart';

import '../../domain/article.dart';
import 'story_art.dart';

/// A miniature front page, used by onboarding and sign-in.
class FrontPageArtwork extends StatelessWidget {
  const FrontPageArtwork({super.key});

  static const _ink = Color(0xFF1B1B1F);
  static const _paper = Color(0xFFFFFDF8);

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: const Color(0xFFB91C1C),
    child: FittedBox(
      fit: BoxFit.cover,
      clipBehavior: Clip.hardEdge,
      alignment: Alignment.topCenter,
      child: SizedBox(
        width: 330,
        height: 400,
        child: Stack(
          children: [
            Positioned(
              top: 34,
              left: 34,
              right: 34,
              child: Transform.rotate(
                angle: -.045,
                child: Container(
                  height: 420,
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  decoration: const BoxDecoration(
                    color: _paper,
                    boxShadow: [
                      BoxShadow(
                        color: Color(0x55000000),
                        blurRadius: 24,
                        offset: Offset(0, 12),
                      ),
                    ],
                  ),
                  child: const _Paper(ink: _ink),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _Paper extends StatelessWidget {
  const _Paper({required this.ink});

  final Color ink;

  TextStyle _serif(double size) => TextStyle(
    fontFamily: BrandFont.playfairDisplay.family,
    fontWeight: FontWeight.w700,
    fontSize: size,
    height: 1.15,
    color: ink,
  );

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text('Newswire', textAlign: TextAlign.center, style: _serif(34)),
      Container(height: 2, color: ink, margin: const EdgeInsets.only(top: 4)),
      Container(height: 1, color: ink, margin: const EdgeInsets.only(top: 2)),
      const SizedBox(height: 10),
      const SizedBox(
        height: 118,
        child: StoryArt(
          category: NewsCategory.world,
          seed: 7,
          color: Color(0xFF1E3A5F),
        ),
      ),
      const SizedBox(height: 10),
      Text('Two islands agree to share one lighthouse', style: _serif(19)),
      const SizedBox(height: 10),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 14,
        children: [
          Expanded(child: _Lines(ink, 9)),
          Expanded(child: _Lines(ink, 9)),
        ],
      ),
    ],
  );
}

class _Lines extends StatelessWidget {
  const _Lines(this.ink, this.count);

  final Color ink;
  final int count;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (var i = 0; i < count; i++)
        FractionallySizedBox(
          widthFactor: i % 4 == 3 ? .6 : 1,
          child: Container(
            height: 5,
            margin: const EdgeInsets.only(bottom: 6),
            color: ink.withValues(alpha: .22),
          ),
        ),
    ],
  );
}

/// Highlighted paragraph with a note, used by onboarding.
class HighlightArtwork extends StatelessWidget {
  const HighlightArtwork({super.key});

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: const Color(0xFF1E3A5F),
    child: Center(
      child: FittedBox(
        child: Container(
          width: 300,
          margin: const EdgeInsets.all(28),
          padding: const EdgeInsets.all(22),
          color: const Color(0xFFFFFDF8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _Lines(Color(0xFF1B1B1F), 4),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: const BoxDecoration(
                  color: Color(0x44F2B63C),
                  border: Border(
                    left: BorderSide(color: Color(0xFFF2B63C), width: 5),
                  ),
                ),
                child: Text(
                  '"The first call I made was to my sister, who lives next door."',
                  style: TextStyle(
                    fontFamily: BrandFont.playfairDisplay.family,
                    fontSize: 20,
                    height: 1.35,
                    color: const Color(0xFF1B1B1F),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              const Row(
                children: [
                  Icon(
                    Icons.edit_note_rounded,
                    size: 20,
                    color: Color(0xFFB91C1C),
                  ),
                  SizedBox(width: 6),
                  Text(
                    'Read this one to Grandma',
                    style: TextStyle(
                      color: Color(0xFF1B1B1F),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              const _Lines(Color(0xFF1B1B1F), 4),
            ],
          ),
        ),
      ),
    ),
  );
}
