import 'package:flutter/gestures.dart';
import 'package:snapgrid/core/core.dart';

import '../../domain/creator.dart';
import '../pages/creator_page.dart';
import '../pages/topic_page.dart';
import 'lookups.dart';

/// Text whose #tags and @names open the matching page.
class RichCaption extends StatefulWidget {
  const RichCaption(this.text, {super.key, this.maxLines, this.style});

  final String text;
  final int? maxLines;
  final TextStyle? style;

  @override
  State<RichCaption> createState() => _RichCaptionState();
}

class _RichCaptionState extends State<RichCaption> {
  final _recognizers = <TapGestureRecognizer>[];

  @override
  void dispose() {
    _clear();
    super.dispose();
  }

  void _clear() {
    for (final recognizer in _recognizers) {
      recognizer.dispose();
    }
    _recognizers.clear();
  }

  void _open(String token) {
    final value = token.substring(1).toLowerCase();
    if (token.startsWith('#')) {
      context.push<void>(TopicPage.tag(value));
      return;
    }
    final creator = context
        .read<CreatorsCubit>()
        .items
        .where((c) => c.handle == value)
        .firstOrNull;
    if (creator == null) {
      context.toast('No account named @$value');
    } else if (creator.id != me) {
      context.push<void>(CreatorPage(id: creator.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    _clear();
    final spans = <TextSpan>[];
    var from = 0;
    for (final match in RegExp(
      r'#[A-Za-z0-9_]+|@[a-z0-9_]+(\.[a-z0-9_]+)*',
    ).allMatches(widget.text)) {
      final token = match.group(0)!;
      final recognizer = TapGestureRecognizer()..onTap = () => _open(token);
      _recognizers.add(recognizer);
      spans
        ..add(TextSpan(text: widget.text.substring(from, match.start)))
        ..add(
          TextSpan(
            text: token,
            recognizer: recognizer,
            style: TextStyle(
              color: context.colors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        );
      from = match.end;
    }
    spans.add(TextSpan(text: widget.text.substring(from)));
    return Text.rich(
      TextSpan(children: spans),
      maxLines: widget.maxLines,
      overflow: widget.maxLines == null ? null : TextOverflow.ellipsis,
      style: widget.style ?? context.text.bodyLarge,
    );
  }
}
