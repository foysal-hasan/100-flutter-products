import 'package:podwave/core/core.dart';

import '../../domain/podcast.dart';
import 'cover_art.dart';
import 'waveform.dart';

const _covers = [
  ('Cold Harbour', 0xFFBE123C, 'harbour'),
  ('Curious Matter', 0xFF0EA5A4, 'orbits'),
  ('Second Helping', 0xFFEA580C, 'bowl'),
  ('Side Streets', 0xFF7C3AED, 'streets'),
  ('Quiet Hours', 0xFF475569, 'moon'),
  ('Stack & Tea', 0xFF2563EB, 'blocks'),
  ('Extra Time', 0xFF16A34A, 'pitch'),
  ('Overheard Birds', 0xFF4D7C0F, 'hills'),
  ('Plain Business', 0xFFD97706, 'steps'),
];

Show _show((String, int, String) cover) => Show(
  id: cover.$3,
  title: cover.$1,
  host: '',
  topic: '',
  about: '',
  colorValue: cover.$2,
  motif: cover.$3,
  isSubscribed: false,
);

/// Tilted wall of covers, used by onboarding and sign-in.
class CoverWallArtwork extends StatelessWidget {
  const CoverWallArtwork({super.key});

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(28),
    child: ColoredBox(
      color: const Color(0xFF241A3A),
      child: FittedBox(
        fit: BoxFit.cover,
        clipBehavior: Clip.hardEdge,
        child: SizedBox(
          width: 360,
          height: 360,
          child: OverflowBox(
            maxWidth: 480,
            maxHeight: 480,
            child: Transform.rotate(
              angle: -.16,
              child: GridView.count(
                crossAxisCount: 3,
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  for (final cover in _covers)
                    ShowArt(_show(cover), radius: 22),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Player fragment with chapters, used by onboarding.
class ChapterArtwork extends StatelessWidget {
  const ChapterArtwork({super.key});

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(28),
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF7C3AED), Color(0xFF3B1D7A)],
      ),
    ),
    alignment: Alignment.center,
    child: FittedBox(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: SizedBox(
          width: 280,
          child: Theme(
            data: Theme.of(context).copyWith(
              colorScheme: context.colors.copyWith(
                primary: Colors.white,
                onSurface: Colors.white,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IgnorePointer(
                  child: Waveform(
                    seed: 11,
                    progress: .46,
                    marks: const [.25, .5, .75],
                    onSeek: (_) {},
                  ),
                ),
                const SizedBox(height: 20),
                for (final (time, title, isActive) in const [
                  ('00:00', 'Last ferry', false),
                  ('11:43', 'The empty case', true),
                  ('22:58', 'Passenger list', false),
                  ('34:13', 'A name crossed out', false),
                ])
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 7),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 62,
                          child: Text(
                            time,
                            style: const TextStyle(color: Colors.white70),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            title,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: isActive ? Colors.white : Colors.white70,
                            ),
                          ),
                        ),
                        if (isActive)
                          const Icon(
                            Icons.bookmark_rounded,
                            color: Color(0xFFF59E0B),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
