import 'package:flutter/gestures.dart';
import 'package:threadly/core/core.dart';

import '../../domain/writer.dart';
import '../cubits/reading_cubit.dart';
import '../pages/search_page.dart';
import '../pages/writer_page.dart';
import 'lookups.dart';

/// Note text with tappable #tags and @names, at the preferred size.
class NoteBody extends StatefulWidget {
  const NoteBody(this.text, {super.key, this.style, this.maxLines});

  final String text;
  final TextStyle? style;
  final int? maxLines;

  @override
  State<NoteBody> createState() => _NoteBodyState();
}

class _NoteBodyState extends State<NoteBody> {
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
    if (token.startsWith('#')) {
      context.push<void>(SearchPage(query: token.toLowerCase()));
      return;
    }
    final handle = token.substring(1).toLowerCase();
    final writer = context
        .read<WritersCubit>()
        .items
        .where((w) => w.handle == handle)
        .firstOrNull;
    if (writer == null) {
      context.toast('No account named $token');
    } else if (writer.id != me) {
      context.push<void>(WriterPage(id: writer.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    _clear();
    final scale = context.select((ReadingCubit c) => c.state.textScale);
    final base = (widget.style ?? context.text.bodyLarge)!;
    final spans = <TextSpan>[];
    var from = 0;
    for (final match in RegExp(r'[#@]\w+').allMatches(widget.text)) {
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
              color: context.colors.tertiary,
              fontWeight: FontWeight.w500,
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
      style: base.copyWith(
        fontSize: base.fontSize! * scale,
        height: 1.42,
        letterSpacing: 0,
      ),
    );
  }
}
