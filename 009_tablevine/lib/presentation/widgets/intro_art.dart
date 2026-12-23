import 'package:tablevine/core/core.dart';

import 'venue_art.dart';

/// Onboarding: three restaurants stacked like posters.
class IntroStreet extends StatelessWidget {
  const IntroStreet({super.key});

  @override
  Widget build(BuildContext context) => const Column(
    spacing: Gap.md,
    children: [
      Expanded(
        flex: 5,
        child: SizedBox.expand(
          child: SceneArt(scene: 'bistro', color: Color(0xFF6B2338)),
        ),
      ),
      Expanded(
        flex: 4,
        child: Row(
          spacing: Gap.md,
          children: [
            Expanded(
              child: SizedBox.expand(
                child: SceneArt(scene: 'counter', color: Color(0xFF2E3E50)),
              ),
            ),
            Expanded(
              child: SizedBox.expand(
                child: SceneArt(scene: 'greenhouse', color: Color(0xFF3F6B45)),
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

/// Onboarding: a watched evening that just opened up.
class IntroAlert extends StatelessWidget {
  const IntroAlert({super.key});

  @override
  Widget build(BuildContext context) => SceneArt(
    scene: 'harbour',
    color: const Color(0xFF3B5B7A),
    child: Align(
      alignment: Alignment.bottomCenter,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: AppCard(
          child: Row(
            spacing: Gap.md,
            children: [
              Icon(
                Icons.notifications_active_rounded,
                color: context.colors.primary,
              ),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'A table opened at Tern',
                      style: context.text.titleMedium,
                    ),
                    Text(
                      'Saturday, 19:30, two guests',
                      style: context.text.bodyMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class AuthBanner extends StatelessWidget {
  const AuthBanner({super.key});

  @override
  Widget build(BuildContext context) =>
      const SceneArt(scene: 'arch', color: Color(0xFF7A1F3D));
}
