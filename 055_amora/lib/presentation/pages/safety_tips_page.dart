import 'package:amora/core/core.dart';

import '../safety/safety_page.dart';

/// Advice and shortcuts to every safety tool.
class SafetyTipsPage extends StatelessWidget {
  const SafetyTipsPage({super.key});

  static const _tips = [
    (
      Icons.forum_outlined,
      'Keep it here at first',
      'Chat in Amora until you have met. Reports work best with the messages '
          'at hand.',
    ),
    (
      Icons.money_off_rounded,
      'Never send money',
      'Not for flights, customs or emergencies. Real matches do not ask.',
    ),
    (
      Icons.storefront_outlined,
      'Meet in public',
      'Pick a place with people around and make your own way there and back.',
    ),
    (
      Icons.people_outline_rounded,
      'Tell a friend',
      'Every planned date has a button that copies who, where and when.',
    ),
    (
      Icons.exit_to_app_rounded,
      'Leave when you want',
      'You owe nobody an explanation. Unmatch or block at any time.',
    ),
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Safety centre')),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
      children: [
        AppCard(
          color: context.colors.tertiary.withValues(alpha: 0.12),
          onTap: () => context.push<void>(const SafetyPage()),
          child: Row(
            spacing: 14,
            children: [
              Icon(
                Icons.shield_rounded,
                size: 32,
                color: context.colors.tertiary,
              ),
              Expanded(
                child: Text(
                  'Blocked people and reports',
                  style: context.text.titleMedium,
                ),
              ),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
        const SizedBox(height: 10),
        for (final (icon, title, body) in _tips)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 16,
              children: [
                Icon(icon, size: 26, color: context.colors.primary),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 2,
                    children: [
                      Text(title, style: context.text.titleMedium),
                      Text(
                        body,
                        style: context.text.bodyMedium?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 8),
        Text(
          'In immediate danger, call your local emergency number first.',
          style: context.text.titleSmall,
        ),
      ],
    ),
  );
}
