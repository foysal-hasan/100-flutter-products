import 'package:moodlight/core/core.dart';

import '../../domain/calm.dart';
import '../../domain/mood_entry.dart';
import '../widgets/fields.dart';
import '../widgets/layout.dart';
import '../widgets/mood_context.dart';
import '../widgets/mood_face.dart';
import 'breathe_page.dart';
import 'support_page.dart';

class CalmPage extends StatelessWidget {
  const CalmPage({super.key});

  @override
  Widget build(BuildContext context) {
    final sessions = [...context.sessions]
      ..sort((a, b) => b.at.compareTo(a.at));
    final lift = averageLift(sessions);
    final minutes = sessions.fold<int>(0, (s, x) => s + x.seconds) / 60;
    return Scaffold(
      appBar: AppBar(title: const Text('Calm')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          for (final (i, pattern) in BreathPattern.values.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _PatternCard(
                pattern: pattern,
                color: [
                  context.colors.primary,
                  context.colors.tertiary,
                  const Color(0xFF4F9DC7),
                ][i],
              ),
            ),
          const SizedBox(height: 4),
          InfoRow(
            leading: TintedIcon(
              Icons.volunteer_activism_rounded,
              color: context.colors.primary,
            ),
            title: 'My support plan',
            subtitle: 'People to call and things that help',
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => context.push<void>(const SupportPage()),
          ),
          if (sessions.isNotEmpty) ...[
            const SectionHeader('Your sessions'),
            AppCard(
              child: MetricGrid(
                metrics: [
                  Metric(label: 'Sessions', value: '${sessions.length}'),
                  Metric(label: 'Minutes', value: '${minutes.round()}'),
                  Metric(
                    label: 'Mood change',
                    value: lift == null
                        ? '--'
                        : '${lift >= 0 ? '+' : ''}${lift.toStringAsFixed(1)}',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            for (final session in sessions.take(10))
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _SessionRow(session: session),
              ),
          ],
        ],
      ),
    );
  }
}

class _PatternCard extends StatelessWidget {
  const _PatternCard({required this.pattern, required this.color});

  final BreathPattern pattern;
  final Color color;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.all(18),
    color: Color.alphaBlend(
      color.withValues(alpha: 0.14),
      context.colors.surfaceContainerLow,
    ),
    onTap: () => context.sheet<void>((_) => _StartSheet(pattern: pattern)),
    child: Row(
      children: [
        SizedBox.square(
          dimension: 64,
          child: Stack(
            alignment: Alignment.center,
            children: [
              for (final (size, alpha) in const [
                (64.0, 0.18),
                (46.0, 0.3),
                (28.0, 1.0),
              ])
                Container(
                  width: size,
                  height: size,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: color.withValues(alpha: alpha),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(pattern.label, style: context.text.titleLarge),
              Text(pattern.description, style: context.text.bodyMedium),
              const SizedBox(height: 4),
              Text(
                pattern.steps.map((s) => '${s.$2}').join(' - '),
                style: context.text.labelLarge?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _SessionRow extends StatelessWidget {
  const _SessionRow({required this.session});

  final CalmSession session;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(session.pattern.label, style: context.text.titleSmall),
              Text(
                '${Fmt.weekday(session.at)}, ${(session.seconds / 60).round()} min',
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        MoodFace(session.before, size: 30),
        if (session.after != null) ...[
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 6),
            child: Icon(Icons.arrow_forward_rounded, size: 16),
          ),
          MoodFace(session.after!, size: 30),
        ],
      ],
    ),
  );
}

/// Length and mood before a session.
class _StartSheet extends StatefulWidget {
  const _StartSheet({required this.pattern});

  final BreathPattern pattern;

  @override
  State<_StartSheet> createState() => _StartSheetState();
}

class _StartSheetState extends State<_StartSheet> {
  int _minutes = 2;
  Mood? _mood;

  @override
  Widget build(BuildContext context) {
    final mood = _mood;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(widget.pattern.label, style: context.text.headlineSmall),
        const FieldLabel('How long?', top: 16),
        ChoiceChips<int>(
          values: const [1, 2, 3, 5],
          selected: _minutes,
          labelOf: (m) => '$m min',
          onSelected: (m) => setState(() => _minutes = m),
        ),
        const FieldLabel('How do you feel now?'),
        MoodPicker(
          selected: mood,
          size: 44,
          onSelected: (m) => setState(() => _mood = m),
        ),
        const SizedBox(height: 18),
        FilledButton(
          onPressed: mood == null
              ? null
              : () => context
                  ..pop<void>()
                  ..push<void>(
                    BreathePage(
                      pattern: widget.pattern,
                      minutes: _minutes,
                      before: mood,
                    ),
                  ),
          child: Text(mood == null ? 'Choose a face first' : 'Begin'),
        ),
      ],
    );
  }
}
