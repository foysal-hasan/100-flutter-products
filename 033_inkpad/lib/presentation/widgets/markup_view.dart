import 'package:flutter/gestures.dart';
import 'package:inkpad/core/core.dart';

import '../../domain/markup.dart';

/// Renders a note body. Checklists and links react when callbacks are given.
class MarkupView extends StatelessWidget {
  const MarkupView(
    this.body, {
    super.key,
    this.onToggle,
    this.onLink,
    this.maxBlocks,
    this.scale = 1,
  });

  final String body;

  /// Receives the source line of a tapped checklist item.
  final ValueChanged<int>? onToggle;
  final ValueChanged<String>? onLink;

  /// Shows only the first blocks, tightly set, for previews.
  final int? maxBlocks;
  final double scale;

  bool get _compact => maxBlocks != null;

  @override
  Widget build(BuildContext context) {
    var blocks = parseBlocks(body);
    if (_compact) {
      blocks = blocks
          .where((b) => b.text.trim().isNotEmpty)
          .take(maxBlocks!)
          .toList();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [for (final block in blocks) _block(context, block)],
    );
  }

  Widget _block(BuildContext context, Block block) {
    final muted = context.colors.onSurfaceVariant;
    final base = (_compact ? context.text.bodyMedium : context.text.bodyLarge)!;
    final style = base.copyWith(
      height: _compact ? 1.4 : 1.6,
      fontSize: base.fontSize! * scale,
    );
    final gap = EdgeInsets.symmetric(vertical: _compact ? 1 : 3);
    Widget text(TextStyle style) => MarkupText(
      block.text,
      style: style,
      onLink: onLink,
      maxLines: _compact ? 4 : null,
    );
    Widget row(Widget leading, TextStyle style) => Padding(
      padding: gap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          leading,
          SizedBox(width: _compact ? 6 : 10),
          Expanded(child: text(style)),
        ],
      ),
    );
    final lineHeight = style.fontSize! * style.height!;
    switch (block.type) {
      case BlockType.heading:
        final heading = switch (block.level) {
          _ when _compact => style.copyWith(fontWeight: FontWeight.w700),
          1 => context.text.headlineSmall!,
          2 => context.text.titleLarge!,
          _ => context.text.titleMedium!,
        };
        return Padding(
          padding: _compact ? gap : const EdgeInsets.only(top: 14, bottom: 4),
          child: text(
            _compact
                ? heading
                : heading.copyWith(fontSize: heading.fontSize! * scale),
          ),
        );
      case BlockType.bullet:
        return row(
          SizedBox(
            height: lineHeight,
            width: _compact ? 8 : 14,
            child: Center(
              child: Container(
                width: 5,
                height: 5,
                decoration: BoxDecoration(color: muted, shape: BoxShape.circle),
              ),
            ),
          ),
          style,
        );
      case BlockType.numbered:
        return row(
          Text(
            '${block.marker}.',
            style: style.copyWith(color: muted, fontWeight: FontWeight.w600),
          ),
          style,
        );
      case BlockType.check:
        return InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: onToggle == null ? null : () => onToggle!(block.line),
          child: Semantics(
            checked: block.done,
            child: row(
              SizedBox(
                height: lineHeight,
                child: Icon(
                  block.done
                      ? Icons.check_box_rounded
                      : Icons.check_box_outline_blank_rounded,
                  size: _compact ? 16 : 22,
                  color: block.done ? context.colors.primary : muted,
                ),
              ),
              block.done
                  ? style.copyWith(
                      color: muted,
                      decoration: TextDecoration.lineThrough,
                    )
                  : style,
            ),
          ),
        );
      case BlockType.quote:
        return Container(
          margin: gap,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(color: context.colors.primary, width: 3),
            ),
          ),
          child: text(style.copyWith(fontStyle: FontStyle.italic)),
        );
      case BlockType.rule:
        return const Divider(height: 28);
      case BlockType.paragraph:
        return Padding(
          padding: gap,
          child: block.text.trim().isEmpty
              ? SizedBox(height: 8 * scale)
              : text(style),
        );
    }
  }
}

/// Text with inline markup. Owns the tap recognisers of its links.
class MarkupText extends StatefulWidget {
  const MarkupText(
    this.text, {
    super.key,
    required this.style,
    this.onLink,
    this.maxLines,
  });

  final String text;
  final TextStyle style;
  final ValueChanged<String>? onLink;
  final int? maxLines;

  @override
  State<MarkupText> createState() => _MarkupTextState();
}

class _MarkupTextState extends State<MarkupText> {
  final List<TapGestureRecognizer> _taps = [];

  void _disposeTaps() {
    for (final tap in _taps) {
      tap.dispose();
    }
    _taps.clear();
  }

  @override
  void dispose() {
    _disposeTaps();
    super.dispose();
  }

  TapGestureRecognizer? _tap(String title) {
    if (widget.onLink == null) return null;
    final tap = TapGestureRecognizer()..onTap = () => widget.onLink!(title);
    _taps.add(tap);
    return tap;
  }

  @override
  Widget build(BuildContext context) {
    _disposeTaps();
    return Text.rich(
      TextSpan(
        children: [
          for (final (:style, :text) in parseInline(widget.text))
            switch (style) {
              SpanStyle.plain => TextSpan(text: text),
              SpanStyle.bold => TextSpan(
                text: text,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              SpanStyle.italic => TextSpan(
                text: text,
                style: const TextStyle(fontStyle: FontStyle.italic),
              ),
              SpanStyle.code => TextSpan(
                text: text,
                style: TextStyle(
                  fontFamily: 'monospace',
                  backgroundColor: context.colors.outlineVariant,
                ),
              ),
              SpanStyle.link => TextSpan(
                text: text,
                recognizer: _tap(text),
                style: TextStyle(
                  color: _linkColor(context),
                  fontWeight: FontWeight.w600,
                  decoration: TextDecoration.underline,
                  decorationColor: _linkColor(context).withValues(alpha: 0.4),
                ),
              ),
            },
        ],
      ),
      style: widget.style,
      maxLines: widget.maxLines,
      overflow: widget.maxLines == null ? null : TextOverflow.ellipsis,
    );
  }

  /// Darker than the brand colour, which is too light for small text.
  Color _linkColor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.light
      ? const Color(0xFF92600A)
      : context.colors.primary;
}
