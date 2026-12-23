import 'package:calendo/core/core.dart';

import '../../domain/event.dart';
import '../widgets/calendar_form.dart';
import 'calendo_settings_page.dart';
import 'calendar_detail_page.dart';
import 'find_time_page.dart';
import 'insights_page.dart';
import 'people_page.dart';
import 'templates_page.dart';

class CalendarsPage extends StatelessWidget {
  const CalendarsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final events = context.watch<CollectionCubit<CalendarEvent>>().state.items;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Calendars'),
        actions: [
          IconButton(
            tooltip: 'New calendar',
            onPressed: () => context.sheet<void>((_) => const CalendarForm()),
            icon: const Icon(Icons.add_rounded),
          ),
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push<void>(const CalendoSettingsPage()),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: CollectionView<EventCalendar>(
        builder: (context, calendars) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
          children: [
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  for (final (i, c) in calendars.indexed) ...[
                    if (i > 0) const Divider(indent: 56),
                    _CalendarTile(
                      calendar: c,
                      count: events.where((e) => e.calendarId == c.id).length,
                    ),
                  ],
                ],
              ),
            ),
            const SectionHeader('Plan'),
            GridView(
              shrinkWrap: true,
              padding: EdgeInsets.zero,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 260,
                mainAxisExtent: 116,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
              ),
              children: const [
                _Tool(
                  icon: Icons.auto_awesome_rounded,
                  title: 'Find a time',
                  body: 'When everyone is free',
                  page: FindTimePage(),
                ),
                _Tool(
                  icon: Icons.insights_rounded,
                  title: 'Time insights',
                  body: 'Where your week goes',
                  page: InsightsPage(),
                ),
                _Tool(
                  icon: Icons.group_outlined,
                  title: 'People',
                  body: 'Guests and history',
                  page: PeoplePage(),
                ),
                _Tool(
                  icon: Icons.bolt_rounded,
                  title: 'Templates',
                  body: 'Events you reuse',
                  page: TemplatesPage(),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CalendarTile extends StatelessWidget {
  const _CalendarTile({required this.calendar, required this.count});

  final EventCalendar calendar;
  final int count;

  @override
  Widget build(BuildContext context) => ListTile(
    onTap: () =>
        context.push<void>(CalendarDetailPage(calendarId: calendar.id)),
    leading: Icon(Icons.circle, color: Color(calendar.color)),
    title: Text(calendar.name),
    subtitle: Text(count == 1 ? '1 entry' : '$count entries'),
    trailing: Switch(
      value: calendar.visible,
      activeTrackColor: Color(calendar.color),
      onChanged: (v) => context.read<CollectionCubit<EventCalendar>>().update(
        calendar.copyWith(visible: v),
      ),
    ),
  );
}

class _Tool extends StatelessWidget {
  const _Tool({
    required this.icon,
    required this.title,
    required this.body,
    required this.page,
  });

  final IconData icon;
  final String title;
  final String body;
  final Widget page;

  @override
  Widget build(BuildContext context) => AppCard(
    onTap: () => context.push<void>(page),
    padding: const EdgeInsets.all(14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: context.colors.primary),
        const Spacer(),
        Text(title, style: context.text.titleSmall),
        Text(
          body,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.text.bodySmall?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ],
    ),
  );
}
