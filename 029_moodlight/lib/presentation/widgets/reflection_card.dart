import 'package:moodlight/core/core.dart';

import '../../domain/reflection.dart';
import '../pages/reflection_page.dart';

class ReflectionCard extends StatelessWidget {
  const ReflectionCard({super.key, required this.reflection});

  final Reflection reflection;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: AppCard(
      onTap: () => context.push<void>(
        ReflectionPage(prompt: reflection.prompt, reflection: reflection),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            Fmt.weekday(reflection.at),
            style: context.text.labelMedium?.copyWith(
              color: context.colors.tertiary,
            ),
          ),
          const SizedBox(height: 4),
          Text(reflection.prompt, style: context.text.titleMedium),
          const SizedBox(height: 6),
          Text(
            reflection.answer,
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
            style: context.text.bodyLarge,
          ),
        ],
      ),
    ),
  );
}
