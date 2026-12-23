import 'package:daybook/core/core.dart';

/// Markup buttons and the word goal, docked above the keyboard.
class FormatBar extends StatelessWidget {
  const FormatBar({
    super.key,
    required this.words,
    required this.goal,
    required this.onMark,
  });

  final int words;
  final int goal;
  final ValueChanged<String> onMark;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: Material(
      color: context.colors.surfaceContainerLow,
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            LinearProgressIndicator(
              value: (words / goal).clamp(0, 1),
              minHeight: 3,
              backgroundColor: context.colors.outlineVariant,
            ),
            Row(
              children: [
                const SizedBox(width: 6),
                for (final (tooltip, icon, mark) in const [
                  ('Heading', Icons.title_rounded, '# '),
                  ('Bold', Icons.format_bold_rounded, '**'),
                  ('Italic', Icons.format_italic_rounded, '*'),
                  ('Quote', Icons.format_quote_rounded, '> '),
                  ('List', Icons.format_list_bulleted_rounded, '- '),
                ])
                  IconButton(
                    tooltip: tooltip,
                    onPressed: () => onMark(mark),
                    icon: Icon(icon, size: 21),
                  ),
                Expanded(
                  child: Text(
                    '$words / $goal words',
                    textAlign: TextAlign.end,
                    maxLines: 1,
                    style: context.text.bodySmall,
                  ),
                ),
                const SizedBox(width: 16),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}
