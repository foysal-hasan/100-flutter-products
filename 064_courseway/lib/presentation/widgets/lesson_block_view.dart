import 'package:courseway/core/core.dart';

import '../../domain/course.dart';

/// Joins consecutive code lines so they render as one listing.
List<List<LessonBlock>> groupBlocks(List<LessonBlock> blocks) {
  final groups = <List<LessonBlock>>[];
  for (final block in blocks) {
    if (block.kind == BlockKind.code &&
        groups.isNotEmpty &&
        groups.last.first.kind == BlockKind.code) {
      groups.last.add(block);
    } else {
      groups.add([block]);
    }
  }
  return groups;
}

/// One paragraph, callout or code listing. Holding a text quotes it in a note.
class LessonBlockView extends StatelessWidget {
  const LessonBlockView({
    super.key,
    required this.blocks,
    required this.onQuote,
  });

  final List<LessonBlock> blocks;
  final ValueChanged<String> onQuote;

  @override
  Widget build(BuildContext context) {
    final text = blocks.first.text;
    final body = context.text.bodyLarge?.copyWith(fontSize: 17, height: 1.6);
    final view = switch (blocks.first.kind) {
      BlockKind.p => Text(text, style: body),
      BlockKind.key => _Callout(
        label: 'Key idea',
        icon: Icons.key_rounded,
        color: context.colors.primary,
        text: text,
        style: body?.copyWith(fontWeight: FontWeight.w600),
      ),
      BlockKind.ex => _Callout(
        label: 'Example',
        icon: Icons.format_quote_rounded,
        color: context.colors.tertiary,
        text: text,
        style: body,
      ),
      BlockKind.tip => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Icon(
              Icons.lightbulb_outline_rounded,
              color: context.colors.tertiary,
            ),
          ),
          Expanded(child: Text(text, style: body)),
        ],
      ),
      BlockKind.code => _Code(lines: [for (final b in blocks) b.text]),
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: blocks.first.kind == BlockKind.code
          ? view
          : GestureDetector(
              behavior: HitTestBehavior.opaque,
              onLongPress: () => onQuote(text),
              child: view,
            ),
    );
  }
}

class _Callout extends StatelessWidget {
  const _Callout({
    required this.label,
    required this.icon,
    required this.color,
    required this.text,
    required this.style,
  });

  final String label;
  final IconData icon;
  final Color color;
  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.11),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 6,
      children: [
        Row(
          spacing: 6,
          children: [
            Icon(icon, size: 18, color: color),
            Text(label, style: context.text.labelLarge),
          ],
        ),
        Text(text, style: style),
      ],
    ),
  );
}

class _Code extends StatelessWidget {
  const _Code({required this.lines});

  final List<String> lines;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    decoration: BoxDecoration(
      color: const Color(0xFF12312F),
      borderRadius: BorderRadius.circular(14),
    ),
    child: SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.all(16),
      child: Text(
        lines.join('\n'),
        style: context.text.bodyLarge?.copyWith(
          color: const Color(0xFFE6F2EF),
          fontFeatures: const [FontFeature.tabularFigures()],
          height: 1.6,
          fontSize: 15,
        ),
      ),
    ),
  );
}
