import 'package:cinelog/core/core.dart';

import '../film_context.dart';

/// Review text that stays covered while it contains spoilers.
class ReviewText extends StatefulWidget {
  const ReviewText(
    this.text, {
    super.key,
    required this.hasSpoilers,
    this.maxLines,
  });

  final String text;
  final bool hasSpoilers;
  final int? maxLines;

  @override
  State<ReviewText> createState() => _ReviewTextState();
}

class _ReviewTextState extends State<ReviewText> {
  bool _revealed = false;

  @override
  Widget build(BuildContext context) {
    if (widget.hasSpoilers && context.prefs.hideSpoilers && !_revealed) {
      return InkWell(
        onTap: () => setState(() => _revealed = true),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            spacing: 6,
            children: [
              Icon(
                Icons.visibility_off_outlined,
                size: 18,
                color: context.colors.tertiary,
              ),
              const Flexible(child: Text('Contains spoilers. Tap to read.')),
            ],
          ),
        ),
      );
    }
    return Text(
      widget.text,
      maxLines: widget.maxLines,
      overflow: widget.maxLines == null ? null : TextOverflow.ellipsis,
      style: context.text.bodyLarge?.copyWith(fontSize: 15, height: 1.4),
    );
  }
}
