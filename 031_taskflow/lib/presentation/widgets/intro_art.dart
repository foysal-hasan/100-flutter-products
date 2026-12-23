import 'package:taskflow/core/core.dart';

/// Onboarding illustration: a day filling up with real-looking tasks.
class PlannerArt extends StatelessWidget {
  const PlannerArt({super.key, this.compact = false});

  final bool compact;

  static const _tasks = [
    ('Review homepage wireframes', '45m', Color(0xFFE5484D), true),
    ('Fix login token refresh', '1h 30m', Color(0xFFE5484D), false),
    ('Read chapter 6', '40m', Color(0xFFD97706), false),
    ('Water the plants', '10m', Color(0xFF3B82F6), false),
  ];

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(28),
    child: Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF6366F1), Color(0xFF312E81)],
        ),
      ),
      padding: const EdgeInsets.all(22),
      child: FittedBox(
        child: SizedBox(
          width: 300,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    '3 tasks to go',
                    style: context.text.headlineSmall?.copyWith(
                      color: Colors.white,
                    ),
                  ),
                  const Spacer(),
                  const Icon(
                    Icons.local_fire_department_rounded,
                    color: Color(0xFFFBBF24),
                  ),
                ],
              ),
              const SizedBox(height: Gap.md),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: const LinearProgressIndicator(
                  value: 0.4,
                  minHeight: 8,
                  color: Color(0xFFFBBF24),
                  backgroundColor: Colors.white24,
                ),
              ),
              const SizedBox(height: Gap.lg),
              for (final task in _tasks.take(compact ? 2 : 4))
                _ArtRow(task: task),
            ],
          ),
        ),
      ),
    ),
  );
}

class _ArtRow extends StatelessWidget {
  const _ArtRow({required this.task});

  final (String, String, Color, bool) task;

  @override
  Widget build(BuildContext context) {
    final (title, estimate, color, done) = task;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(
            done ? Icons.check_circle_rounded : Icons.circle_outlined,
            size: 20,
            color: done ? const Color(0xFF4F46E5) : color,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              style: context.text.titleSmall?.copyWith(
                color: done ? const Color(0xFF8B8D98) : const Color(0xFF1E1F2B),
                decoration: done ? TextDecoration.lineThrough : null,
              ),
            ),
          ),
          Text(
            estimate,
            style: context.text.labelMedium?.copyWith(
              color: const Color(0xFF62646F),
            ),
          ),
        ],
      ),
    );
  }
}
