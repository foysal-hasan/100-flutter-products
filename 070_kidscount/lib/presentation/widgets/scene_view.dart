import 'package:kidscount/core/core.dart';

import '../../domain/question.dart';
import 'countable.dart';
import 'shape_view.dart';

/// Picture of a question. Scales down to the space it gets.
class SceneView extends StatelessWidget {
  const SceneView(this.scene, {super.key, required this.color});

  final Scene scene;
  final Color color;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Padding(
      padding: const EdgeInsets.all(8),
      child: switch (scene) {
        NoScene() => const SizedBox.shrink(),
        ObjectsScene(:final count, :final object) => CountableGroup(
          count: count,
          object: object,
          size: count <= 3
              ? 116
              : count <= 5
              ? 86
              : 70,
        ),
        SumScene(isMinus: true, :final first, :final second, :final object) =>
          Column(
            children: [
              CountableGroup(
                count: first,
                object: object,
                size: first <= 3 ? 100 : 68,
                gone: second,
              ),
              const SizedBox(height: 8),
              _Sum('$first - $second = ?', color),
            ],
          ),
        SumScene(:final first, :final second, :final object) => Column(
          children: [
            Row(
              children: [
                CountableGroup(count: first, object: object, size: 64),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Icon(Icons.add_rounded, size: 44, color: color),
                ),
                CountableGroup(count: second, object: object, size: 64),
              ],
            ),
            const SizedBox(height: 8),
            _Sum('$first + $second = ?', color),
          ],
        ),
        RowScene(:final numbers) => Row(
          spacing: 10,
          children: [for (final n in numbers) _NumberBox(n, color)],
        ),
        PatternScene(:final shapes) => Row(
          spacing: 8,
          children: [
            for (final s in shapes) ShapeView(s, size: 72),
            _NumberBox(null, color, size: 76),
          ],
        ),
        TenFrameScene(:final filled) => _TenFrame(filled, color),
      },
    ),
  );
}

class _Sum extends StatelessWidget {
  const _Sum(this.text, this.color);

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: context.text.displaySmall?.copyWith(color: context.colors.onSurface),
  );
}

class _NumberBox extends StatelessWidget {
  const _NumberBox(this.number, this.color, {this.size = 84});

  final int? number;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: number == null
          ? color.withValues(alpha: 0.12)
          : context.colors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(
        width: 3,
        color: number == null ? color : context.colors.outlineVariant,
      ),
    ),
    child: Text(
      number == null ? '?' : '$number',
      style: context.text.headlineLarge?.copyWith(
        color: number == null ? color : null,
      ),
    ),
  );
}

class _TenFrame extends StatelessWidget {
  const _TenFrame(this.filled, this.color);

  final int filled;
  final Color color;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '$filled of 10 filled',
    child: Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: context.colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(width: 3, color: color),
      ),
      child: Column(
        children: [
          for (var row = 0; row < 2; row++)
            Row(
              children: [
                for (var i = row * 5; i < row * 5 + 5; i++)
                  Container(
                    width: 52,
                    height: 52,
                    margin: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: i < filled ? color : null,
                      border: Border.all(
                        width: 2.5,
                        color: color.withValues(alpha: 0.35),
                      ),
                    ),
                  ),
              ],
            ),
        ],
      ),
    ),
  );
}
