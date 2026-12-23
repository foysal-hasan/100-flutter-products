import 'package:calendo/core/core.dart';

import 'data/mappers.dart';
import 'domain/contact.dart';
import 'domain/event.dart';
import 'domain/event_template.dart';
import 'presentation/cubits/dismissed_cubit.dart';
import 'presentation/cubits/prefs_cubit.dart';
import 'presentation/cubits/selected_day_cubit.dart';
import 'presentation/pages/agenda_page.dart';
import 'presentation/pages/calendars_page.dart';
import 'presentation/pages/inbox_page.dart';
import 'presentation/pages/month_page.dart';
import 'presentation/pages/schedule_page.dart';
import 'presentation/widgets/brand_artwork.dart';

class CalendoApp extends StatelessWidget {
  const CalendoApp({super.key, required this.services});

  final AppServices services;

  @override
  Widget build(BuildContext context) => BrandedApp(
    services: services,
    title: 'Calendo',
    brand: const Brand(
      color: Color(0xFF2563EB),
      accent: Color(0xFFF97316),
      font: BrandFont.manrope,
      radius: 14,
    ),
    providers: [
      BlocProvider<CollectionCubit<CalendarEvent>>(
        lazy: false,
        create: (_) => CollectionCubit(eventRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<EventCalendar>>(
        lazy: false,
        create: (_) => CollectionCubit(calendarRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<Contact>>(
        lazy: false,
        create: (_) => CollectionCubit(contactRepository(services.api)),
      ),
      BlocProvider<CollectionCubit<EventTemplate>>(
        lazy: false,
        create: (_) => CollectionCubit(templateRepository(services.api)),
      ),
      BlocProvider<PrefsCubit>(create: (_) => PrefsCubit(services)),
      BlocProvider<DismissedCubit>(create: (_) => DismissedCubit(services)),
      BlocProvider<SelectedDayCubit>(create: (_) => SelectedDayCubit()),
    ],
    intro: const [
      IntroSlide(
        icon: Icons.view_day_rounded,
        title: 'Your day, laid out honestly',
        body:
            'Work, home and everything else on one timeline, with overlaps '
            'flagged before they happen.',
        artwork: PlannedDayArtwork(),
      ),
      IntroSlide(
        icon: Icons.bolt_rounded,
        title: 'Type it like you would say it',
        body: 'Calendo reads the day, the time and the place from a sentence.',
        artwork: QuickAddArtwork(),
      ),
      IntroSlide(
        icon: Icons.group_rounded,
        title: 'Find an hour that suits everyone',
        body: 'Pick the guests and choose from times when nobody is busy.',
      ),
    ],
    requiresAccount: true,
    authArtwork: const PlannedDayArtwork(compact: true),
    home: AppShell(
      tabs: [
        const ShellTab(
          label: 'Month',
          icon: Icons.calendar_month_outlined,
          selectedIcon: Icons.calendar_month_rounded,
          page: MonthPage(),
        ),
        const ShellTab(
          label: 'Schedule',
          icon: Icons.view_day_outlined,
          selectedIcon: Icons.view_day_rounded,
          page: SchedulePage(),
        ),
        const ShellTab(
          label: 'Agenda',
          icon: Icons.view_agenda_outlined,
          selectedIcon: Icons.view_agenda_rounded,
          page: AgendaPage(),
        ),
        ShellTab(
          label: 'Inbox',
          icon: Icons.inbox_outlined,
          selectedIcon: Icons.inbox_rounded,
          page: const InboxPage(),
          badge: (context) => watchInbox(context).length,
        ),
        const ShellTab(
          label: 'Calendars',
          icon: Icons.layers_outlined,
          selectedIcon: Icons.layers_rounded,
          page: CalendarsPage(),
        ),
      ],
    ),
  );
}
