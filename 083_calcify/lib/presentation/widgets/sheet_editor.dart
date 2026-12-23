import 'dart:math' as math;

import 'package:calcify/core/core.dart';

import '../../domain/expression.dart';
import '../../domain/number_style.dart';
import '../../domain/sheet.dart';
import 'shared.dart';

/// Multi-line text field with each line's result aligned beside it.
class SheetEditor extends StatelessWidget {
  const SheetEditor({
    super.key,
    required this.controller,
    required this.lines,
    required this.style,
    required this.onChanged,
  });

  final TextEditingController controller;
  final List<SheetLine> lines;
  final NumberStyle style;
  final ValueChanged<String> onChanged;

  /// Room the text field reserves for its cursor.
  static const _caret = 3.0;

  @override
  Widget build(BuildContext context) {
    final text = context.text.bodyLarge!
        .copyWith(
          fontSize: 16,
          height: 1.75,
          letterSpacing: 0,
          color: context.colors.onSurface,
        )
        .maths;
    final strut = StrutStyle.fromTextStyle(text, forceStrutHeight: true);
    return LayoutBuilder(
      builder: (context, box) {
        final inner = box.maxWidth - 40;
        final left = inner * 0.64;
        double heightOf(String line) {
          final painter = TextPainter(
            text: TextSpan(text: line.isEmpty ? ' ' : line, style: text),
            strutStyle: strut,
            textDirection: TextDirection.ltr,
            textScaler: MediaQuery.textScalerOf(context),
          )..layout(maxWidth: left - _caret);
          final height = painter.height;
          painter.dispose();
          return height;
        }

        final source = controller.text.split('\n');
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 80),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: math.max(0, box.maxHeight - 92),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: left,
                  child: TextField(
                    controller: controller,
                    onChanged: onChanged,
                    maxLines: null,
                    minLines: 14,
                    style: text,
                    strutStyle: strut,
                    keyboardType: TextInputType.multiline,
                    autocorrect: false,
                    decoration: const InputDecoration(
                      hintText: 'Tiles: 14 × 32.5',
                      isCollapsed: true,
                      contentPadding: EdgeInsets.zero,
                      filled: false,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                    ),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final (i, line) in lines.indexed)
                        SizedBox(
                          height: heightOf(source[i]),
                          child: _Result(line, style: style),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Result extends StatelessWidget {
  const _Result(this.line, {required this.style});

  final SheetLine line;
  final NumberStyle style;

  @override
  Widget build(BuildContext context) {
    final value = line.value;
    if (line.kind == LineKind.error) {
      return Align(
        alignment: Alignment.bottomRight,
        child: Tooltip(
          message: line.message ?? '',
          triggerMode: TooltipTriggerMode.tap,
          child: Icon(
            Icons.error_outline_rounded,
            size: 20,
            color: context.colors.error,
          ),
        ),
      );
    }
    if (value == null) return const SizedBox.shrink();
    final isTotal = line.kind == LineKind.total;
    // Two decimals keep the column readable; full precision is kept.
    final rounded = value.abs() < 0.01
        ? value
        : double.parse(value.toStringAsFixed(2));
    return DecoratedBox(
      decoration: BoxDecoration(
        border: isTotal
            ? Border(top: BorderSide(color: context.colors.primary))
            : null,
      ),
      child: Align(
        alignment: Alignment.centerRight,
        child: FittedBox(
          child: Text(
            style.apply(formatResult(rounded)).replaceFirst('-', '−'),
            style: context.text.titleMedium?.copyWith(
              color: context.colors.primary,
              fontWeight: isTotal ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
