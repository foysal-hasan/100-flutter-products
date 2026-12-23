import 'package:chatterbox/core/core.dart';

import '../../domain/inbox.dart';
import '../cubits/chat_settings_cubit.dart';
import '../cubits/messenger_cubit.dart';
import '../cubits/scheduler_cubit.dart';
import '../safety/safety_cubit.dart';
import '../safety/safety_page.dart';
import 'chat_settings_page.dart';
import 'chat_list_page.dart';
import 'schedule_page.dart';
import 'starred_page.dart';

/// Profile, personal collections and the week at a glance.
class YouPage extends StatelessWidget {
  const YouPage({super.key});

  Future<void> _editAbout(BuildContext context) async {
    final cubit = context.read<ChatSettingsCubit>();
    final value = await showDialog<String>(
      context: context,
      builder: (_) => _AboutDialog(cubit.state.about),
    );
    if (value != null) cubit.setAbout(value);
  }

  @override
  Widget build(BuildContext context) {
    final chats = context.watch<MessengerCubit>().items;
    final about = context.select((ChatSettingsCubit c) => c.state.about);
    final name = context.select(
      (AccountCubit c) => c.state.user?.name ?? 'You',
    );
    final now = DateTime.now();
    final days = messagesPerDay(chats, now);
    final starred = searchMessages(
      chats,
      now: now,
      filter: SearchFilter.starred,
    ).length;
    return Scaffold(
      appBar: AppBar(
        title: const Text('You'),
        actions: [
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push<void>(const ChatSettingsPage()),
            icon: const Icon(Icons.settings_outlined),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          Row(
            children: [
              Avatar(name, size: 72),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: context.text.headlineSmall),
                    InkWell(
                      onTap: () => _editAbout(context),
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          spacing: 6,
                          children: [
                            Flexible(
                              child: Text(
                                about.isEmpty ? 'Add a status' : about,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Icon(
                              Icons.edit_outlined,
                              semanticLabel: 'Edit status',
                              size: 16,
                              color: context.colors.primary,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${days.fold<int>(0, (a, b) => a + b)} messages this week',
                  style: context.text.titleMedium,
                ),
                const SizedBox(height: 16),
                BarChart(
                  height: 120,
                  highlight: 6,
                  format: (v) => v.toInt().toString(),
                  points: [
                    for (final (i, count) in days.indexed)
                      ChartPoint(
                        Fmt.pattern(
                          'E',
                          DateTime(now.year, now.month, now.day - 6 + i),
                        ).substring(0, 2),
                        count.toDouble(),
                      ),
                  ],
                ),
              ],
            ),
          ),
          SettingsSection(
            title: 'Your things',
            children: [
              _Link(
                icon: Icons.star_outline_rounded,
                label: 'Starred messages',
                count: starred,
                page: const StarredPage(),
              ),
              _Link(
                icon: Icons.schedule_send_outlined,
                label: 'Scheduled',
                count: context.watch<SchedulerCubit>().items.length,
                page: const SchedulePage(),
              ),
              _Link(
                icon: Icons.archive_outlined,
                label: 'Archived chats',
                count: chats.where((c) => c.isArchived).length,
                page: const ChatListPage(kind: ChatListKind.archived),
              ),
              _Link(
                icon: Icons.shield_outlined,
                label: 'Blocked, muted and reports',
                count: context.watch<SafetyCubit>().items.length,
                page: const SafetyPage(),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Link extends StatelessWidget {
  const _Link({
    required this.icon,
    required this.label,
    required this.count,
    required this.page,
  });

  final IconData icon;
  final String label;
  final int count;
  final Widget page;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icon),
    title: Text(label),
    trailing: Text('$count', style: context.text.titleSmall),
    onTap: () => context.push<void>(page),
  );
}

class _AboutDialog extends StatefulWidget {
  const _AboutDialog(this.value);

  final String value;

  @override
  State<_AboutDialog> createState() => _AboutDialogState();
}

class _AboutDialogState extends State<_AboutDialog> {
  late final _controller = TextEditingController(text: widget.value);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Your status'),
    content: TextField(
      controller: _controller,
      autofocus: true,
      maxLength: 80,
      decoration: const InputDecoration(hintText: 'What are you up to?'),
    ),
    actions: [
      TextButton(
        onPressed: () => context.pop<void>(),
        child: const Text('Cancel'),
      ),
      TextButton(
        onPressed: () => context.pop(_controller.text),
        child: const Text('Save'),
      ),
    ],
  );
}
