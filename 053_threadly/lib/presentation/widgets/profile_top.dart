import 'package:threadly/core/core.dart';

import '../../domain/writer.dart';

/// Name, bio and follower line of a profile.
class ProfileTop extends StatelessWidget {
  const ProfileTop({
    super.key,
    required this.writer,
    required this.name,
    required this.stats,
    required this.actions,
  });

  final Writer writer;
  final String name;
  final List<(String, VoidCallback?)> stats;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: context.text.headlineMedium),
                  Text(
                    '@${writer.handle}',
                    style: context.text.bodyLarge?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Avatar(name, size: 72),
          ],
        ),
        if (writer.bio.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text(writer.bio, style: context.text.bodyLarge),
        ],
        if (writer.link.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              writer.link,
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.tertiary,
              ),
            ),
          ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 16,
          children: [
            for (final (label, onTap) in stats)
              InkWell(
                onTap: onTap,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text(label, style: context.text.titleSmall),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          spacing: 10,
          children: [for (final action in actions) Expanded(child: action)],
        ),
      ],
    ),
  );
}
