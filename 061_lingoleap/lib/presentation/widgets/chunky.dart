import 'package:lingoleap/core/core.dart';

/// Surface with a solid lower edge that sinks while pressed.
class Chunky extends StatefulWidget {
  const Chunky({
    super.key,
    required this.child,
    required this.color,
    this.edge,
    this.border,
    this.onTap,
    this.shape = BoxShape.rectangle,
    this.radius = 18,
    this.depth = 5,
    this.padding = EdgeInsets.zero,
    this.semanticLabel,
  });

  final Widget child;
  final Color color;

  /// Colour of the lower edge. Defaults to a darker [color].
  final Color? edge;
  final Color? border;
  final VoidCallback? onTap;
  final BoxShape shape;
  final double radius;
  final double depth;
  final EdgeInsets padding;
  final String? semanticLabel;

  @override
  State<Chunky> createState() => _ChunkyState();
}

class _ChunkyState extends State<Chunky> {
  bool _down = false;

  void _press(bool down) {
    if (widget.onTap != null) setState(() => _down = down);
  }

  @override
  Widget build(BuildContext context) {
    final depth = _down ? 1.0 : widget.depth;
    final isCircle = widget.shape == BoxShape.circle;
    return Semantics(
      button: widget.onTap != null,
      label: widget.semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _press(true),
        onTapUp: (_) => _press(false),
        onTapCancel: () => _press(false),
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 90),
          margin: EdgeInsets.only(top: widget.depth - depth, bottom: depth),
          padding: widget.padding,
          decoration: BoxDecoration(
            shape: widget.shape,
            color: widget.color,
            borderRadius: isCircle
                ? null
                : BorderRadius.circular(widget.radius),
            border: widget.border == null
                ? null
                : Border.all(color: widget.border!, width: 2),
            boxShadow: [
              BoxShadow(
                color:
                    widget.edge ??
                    Color.lerp(widget.color, Colors.black, 0.26)!,
                offset: Offset(0, depth),
              ),
            ],
          ),
          child: widget.child,
        ),
      ),
    );
  }
}

/// Answer option in neutral, selected, right and wrong states.
enum OptionTone { idle, selected, right, wrong, faded }

class OptionTile extends StatelessWidget {
  const OptionTile({
    super.key,
    required this.label,
    required this.tone,
    this.onTap,
    this.dense = false,
  });

  final String label;
  final OptionTone tone;
  final VoidCallback? onTap;

  /// Shrinks to the label, for word chips.
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final accent = switch (tone) {
      OptionTone.idle || OptionTone.faded => colors.outlineVariant,
      OptionTone.selected => const Color(0xFF3B82F6),
      OptionTone.right => colors.primary,
      OptionTone.wrong => colors.error,
    };
    final isPlain = tone == OptionTone.idle || tone == OptionTone.faded;
    return Opacity(
      opacity: tone == OptionTone.faded ? 0.35 : 1,
      child: Chunky(
        onTap: onTap,
        color: isPlain
            ? colors.surfaceContainerLow
            : Color.alphaBlend(
                accent.withValues(alpha: 0.16),
                colors.surfaceContainerLow,
              ),
        border: accent,
        edge: Color.alphaBlend(accent, colors.surface),
        depth: dense ? 3 : 4,
        radius: dense ? 12 : 16,
        padding: dense
            ? const EdgeInsets.symmetric(horizontal: 12, vertical: 8)
            : const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        child: dense
            ? Text(label, style: context.text.titleMedium)
            : Row(
                children: [
                  Expanded(child: Text(label, style: context.text.titleMedium)),
                  if (tone == OptionTone.right)
                    Icon(Icons.check_circle_rounded, color: accent)
                  else if (tone == OptionTone.wrong)
                    Icon(Icons.cancel_rounded, color: accent),
                ],
              ),
      ),
    );
  }
}
