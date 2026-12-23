import 'package:amora/core/core.dart';

import '../../domain/profile.dart';
import 'portrait_view.dart';

/// Leaning portrait cards for onboarding and sign-in.
class CoupleArtwork extends StatelessWidget {
  const CoupleArtwork({super.key});

  static const _left = Portrait(skin: 3, hair: 0, style: 3, top: 2);
  static const _right = Portrait(
    skin: 1,
    hair: 2,
    style: 4,
    top: 1,
    backdrop: 1,
  );

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(32),
    child: ColoredBox(
      color: context.colors.primary.withValues(alpha: 0.13),
      child: FittedBox(
        child: SizedBox(
          width: 340,
          height: 330,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Align(
                alignment: const Alignment(-0.72, -0.25),
                child: Transform.rotate(
                  angle: -0.12,
                  child: const _Frame(_left),
                ),
              ),
              Align(
                alignment: const Alignment(0.72, 0.3),
                child: Transform.rotate(
                  angle: 0.11,
                  child: const _Frame(_right),
                ),
              ),
              CircleAvatar(
                radius: 32,
                backgroundColor: context.colors.primary,
                child: Icon(
                  Icons.favorite_rounded,
                  size: 34,
                  color: context.colors.onPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _Frame extends StatelessWidget {
  const _Frame(this.portrait);

  final Portrait portrait;

  @override
  Widget build(BuildContext context) => Container(
    width: 172,
    height: 226,
    padding: const EdgeInsets.all(6),
    decoration: BoxDecoration(
      color: context.colors.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(32),
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(26),
      child: PortraitView(portrait),
    ),
  );
}
