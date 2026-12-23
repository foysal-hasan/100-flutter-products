import 'package:worldclock/core/core.dart';

import 'data/repositories.dart';
import 'domain/alarm.dart';
import 'domain/city.dart';
import 'domain/meeting.dart';
import 'domain/person.dart';
import 'domain/timing.dart';
import 'presentation/cubits/countdowns_cubit.dart';
import 'presentation/cubits/prefs_cubit.dart';
import 'presentation/cubits/ringer_cubit.dart';
import 'presentation/cubits/stopwatch_cubit.dart';
import 'presentation/pages/alarms_page.dart';
import 'presentation/pages/clocks_page.dart';
import 'presentation/pages/meetings_page.dart';
import 'presentation/pages/ring_page.dart';
import 'presentation/pages/team_page.dart';
import 'presentation/pages/tools_page.dart';
import 'presentation/widgets/intro_art.dart';

class WorldClockApp extends StatelessWidget {
  const WorldClockApp({super.key, required this.services});

  final AppServices services;

  @override
  Widget build(BuildContext context) => BrandedApp(
    services: services,
    title: 'WorldClock',
    brand: const Brand(
      color: Color(0xFF334155),
      accent: Color(0xFFF97316),
      font: BrandFont.spaceGrotesk,
      radius: 24,
    ),
    providers: [
      BlocProvider<PrefsCubit>(create: (_) => PrefsCubit(services)),
      BlocProvider<CollectionCubit<City>>(
        lazy: false,
        create: (_) => CollectionCubit(Repositories.cities(services.api)),
      ),
      BlocProvider<CollectionCubit<Person>>(
        lazy: false,
        create: (_) => CollectionCubit(Repositories.people(services.api)),
      ),
      BlocProvider<CollectionCubit<Meeting>>(
        lazy: false,
        create: (_) => CollectionCubit(Repositories.meetings(services.api)),
      ),
      BlocProvider<CollectionCubit<Alarm>>(
        lazy: false,
        create: (_) => CollectionCubit(Repositories.alarms(services.api)),
      ),
      BlocProvider<CollectionCubit<TimerPreset>>(
        lazy: false,
        create: (_) => CollectionCubit(Repositories.presets(services.api)),
      ),
      BlocProvider<CollectionCubit<StopwatchSession>>(
        lazy: false,
        create: (_) => CollectionCubit(Repositories.sessions(services.api)),
      ),
      BlocProvider<StopwatchCubit>(create: (_) => StopwatchCubit(services)),
      BlocProvider<CountdownsCubit>(create: (_) => CountdownsCubit(services)),
      BlocProvider<RingerCubit>(
        create: (context) => RingerCubit(
          alarms: context.read<CollectionCubit<Alarm>>(),
          countdowns: context.read<CountdownsCubit>(),
        ),
      ),
    ],
    intro: const [
      IntroSlide(
        icon: Icons.public_rounded,
        title: 'The whole day at a glance',
        body:
            'See where it is light, who is awake and what time it is in every '
            'city that matters to you.',
        artwork: IntroArt(),
      ),
      IntroSlide(
        icon: Icons.groups_rounded,
        title: 'Meet without the maths',
        body:
            'Pick the people. WorldClock ranks every half hour by who is at '
            'work and who would be asleep.',
      ),
      IntroSlide(
        icon: Icons.update_rounded,
        title: 'No clock-change surprises',
        body:
            'Get told weeks ahead when daylight saving moves a city or a '
            'repeating meeting.',
      ),
    ],
    home: const RingHost(
      child: AppShell(
        tabs: [
          ShellTab(
            label: 'Clocks',
            icon: Icons.public_rounded,
            page: ClocksPage(),
          ),
          ShellTab(
            label: 'Meetings',
            icon: Icons.event_outlined,
            selectedIcon: Icons.event_rounded,
            page: MeetingsPage(),
          ),
          ShellTab(
            label: 'Team',
            icon: Icons.people_outline_rounded,
            selectedIcon: Icons.people_rounded,
            page: TeamPage(),
          ),
          ShellTab(
            label: 'Alarms',
            icon: Icons.alarm_rounded,
            page: AlarmsPage(),
          ),
          ShellTab(
            label: 'Tools',
            icon: Icons.timer_outlined,
            selectedIcon: Icons.timer_rounded,
            page: ToolsPage(),
          ),
        ],
      ),
    ),
  );
}
