import 'package:threadly/core/core.dart';

/// Oversized thread drawn from the app's own rail, for onboarding and sign-in.
class ThreadArtwork extends StatelessWidget {
  const ThreadArtwork({super.key, this.isCompact = false});

  final bool isCompact;

  static const _lines = [
    ('Alex Morgan', 'Write the docs before the feature.', 1.0),
    (
      'Alex Morgan',
      'If you cannot write the sentence, you have not decided.',
      1.0,
    ),
    ('Suki Tamura', 'Docs-first is a cheat code.', 0.8),
    ('Milo Hart', 'Printing this.', 0.6),
  ];

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(20),
    child: ColoredBox(
      color: context.colors.primary,
      child: FittedBox(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: SizedBox(
            width: 290,
            child: Column(
              children: [
                for (final (i, (name, text, opacity))
                    in _lines.take(isCompact ? 2 : 4).indexed)
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Column(
                          children: [
                            Avatar(name, size: 36),
                            if (i < (isCompact ? 1 : 3))
                              Expanded(
                                child: Container(
                                  width: 2.5,
                                  margin: const EdgeInsets.symmetric(
                                    vertical: 4,
                                  ),
                                  color: context.colors.tertiary,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 4, bottom: 26),
                            child: Text(
                              text,
                              style: context.text.titleLarge?.copyWith(
                                fontSize: 19,
                                height: 1.3,
                                color: context.colors.onPrimary.withValues(
                                  alpha: opacity,
                                ),
                              ),
                            ),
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
    ),
  );
}
