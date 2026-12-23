import 'package:meetly/core/core.dart';
import 'package:flutter/services.dart';

import '../../domain/meeting.dart';
import '../../domain/minutes.dart';
import '../meeting_context.dart';
import '../widgets/plan_next_sheet.dart';

/// Shareable summary of a closed meeting.
class MinutesPage extends StatelessWidget {
  const MinutesPage({super.key, required this.meetingId});

  final String meetingId;

  Future<void> _copy(BuildContext context, String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (context.mounted) context.toast('Minutes copied, ready to send');
  }

  @override
  Widget build(BuildContext context) {
    final meeting = context.watchMeeting(meetingId);
    if (meeting == null) return Scaffold(appBar: AppBar());
    final text = writeMinutes(meeting, context.personName);
    return Scaffold(
      appBar: AppBar(title: const Text('Minutes')),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(16),
        child: Row(
          spacing: 10,
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => showPlanNext(context, meeting),
                child: const Text('Plan next'),
              ),
            ),
            Expanded(
              child: FilledButton.icon(
                onPressed: () => _copy(context, text),
                icon: const Icon(Icons.copy_rounded, size: 18),
                label: const Text('Copy'),
              ),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          if (meeting.rating == 0) ...[
            _RateCard(meeting: meeting),
            const SizedBox(height: 14),
          ],
          AppCard(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, section) in text.split('\n\n').indexed)
                  _Section(lines: section.split('\n'), isTitle: i == 0),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RateCard extends StatelessWidget {
  const _RateCard({required this.meeting});

  final Meeting meeting;

  @override
  Widget build(BuildContext context) => AppCard(
    color: context.colors.primary.withValues(alpha: 0.08),
    child: Column(
      children: [
        Text('Was it worth the time?', style: context.text.titleSmall),
        const SizedBox(height: 8),
        RatingStars(
          0,
          size: 36,
          onChanged: (r) =>
              context.meetingsCubit.update(meeting.copyWith(rating: r)),
        ),
      ],
    ),
  );
}

/// First line as a heading, the rest as body text.
class _Section extends StatelessWidget {
  const _Section({required this.lines, required this.isTitle});

  final List<String> lines;
  final bool isTitle;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 18),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 5,
      children: [
        Text(
          lines.first,
          style: isTitle
              ? context.text.headlineSmall
              : context.text.labelLarge?.copyWith(
                  color: context.colors.primary,
                  letterSpacing: 0.4,
                ),
        ),
        for (final line in lines.skip(1)) _Line(line, muted: isTitle),
      ],
    ),
  );
}

/// A bullet, a check box or indented detail, depending on the prefix.
class _Line extends StatelessWidget {
  const _Line(this.line, {required this.muted});

  final String line;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final isDetail = muted || line.startsWith('  ');
    final icon = switch (line) {
      _ when line.startsWith('- [x] ') => Icons.check_circle_rounded,
      _ when line.startsWith('- [ ] ') => Icons.radio_button_unchecked_rounded,
      _ when line.startsWith('- ') => Icons.circle,
      _ => null,
    };
    final isBox = line.startsWith('- [');
    final text = Text(
      icon == null ? line.trim() : line.substring(isBox ? 6 : 2),
      style: isDetail
          ? context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            )
          : context.text.bodyLarge?.copyWith(letterSpacing: 0),
    );
    if (icon == null) {
      return Padding(
        padding: EdgeInsets.only(left: muted || !isDetail ? 0 : 28),
        child: text,
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 28,
          height: 24,
          child: Align(
            alignment: Alignment.centerLeft,
            child: Icon(
              icon,
              size: isBox ? 18 : 7,
              color: context.colors.primary,
            ),
          ),
        ),
        Expanded(child: text),
      ],
    );
  }
}
