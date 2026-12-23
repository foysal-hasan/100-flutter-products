import 'package:flutter/gestures.dart';
import 'package:forumly/core/core.dart';

import '../../domain/forum_view.dart';
import '../../domain/people.dart';
import '../pages/member_page.dart';

/// Post text with tappable `@mentions` of known members.
class MentionText extends StatefulWidget {
  const MentionText(this.text, {super.key, required this.forum, this.style});

  final String text;
  final ForumView forum;
  final TextStyle? style;

  @override
  State<MentionText> createState() => _MentionTextState();
}

class _MentionTextState extends State<MentionText> {
  static final _pattern = RegExp('@[a-zA-Z0-9]+');
  final _taps = <String, TapGestureRecognizer>{};

  @override
  void dispose() {
    for (final tap in _taps.values) {
      tap.dispose();
    }
    super.dispose();
  }

  TapGestureRecognizer _tapFor(Member member) => _taps.putIfAbsent(
    member.id,
    () =>
        TapGestureRecognizer()
          ..onTap = () => context.push<void>(MemberPage(memberId: member.id)),
  );

  @override
  Widget build(BuildContext context) {
    final spans = <InlineSpan>[];
    final highlight = TextStyle(
      color: context.colors.primary,
      fontWeight: FontWeight.w600,
    );
    widget.text.splitMapJoin(
      _pattern,
      onMatch: (match) {
        final handle = match[0]!.substring(1).toLowerCase();
        final member = widget.forum.byHandle(handle);
        spans.add(
          TextSpan(
            text: match[0],
            style: highlight,
            recognizer: member == null ? null : _tapFor(member),
          ),
        );
        return '';
      },
      onNonMatch: (text) {
        spans.add(TextSpan(text: text));
        return '';
      },
    );
    return Text.rich(TextSpan(children: spans), style: widget.style);
  }
}
