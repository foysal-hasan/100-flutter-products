import 'package:splitly/core/core.dart';

import 'data/mappers.dart';
import 'domain/group.dart';
import 'domain/people.dart';
import 'presentation/artwork/splitly_artwork.dart';
import 'presentation/cubits/preferences_cubit.dart';
import 'presentation/cubits/repeating_cubit.dart';
import 'presentation/pages/activity_page.dart';
import 'presentation/pages/friends_page.dart';
import 'presentation/pages/groups_page.dart';
import 'presentation/pages/insights_page.dart';

class SplitlyApp extends StatelessWidget {
  const SplitlyApp({super.key, required this.services});

  final AppServices services;

  CollectionCubit<T> _collection<T extends Entity>(
    String path,
    T Function(Json json) fromJson,
    Json Function(T item) toJson,
  ) => CollectionCubit<T>(
    RestRepository<T>(
      api: services.api,
      path: path,
      fromJson: fromJson,
      toJson: toJson,
    ),
  );

  @override
  Widget build(BuildContext context) => BrandedApp(
    services: services,
    title: 'Splitly',
    brand: const Brand(
      color: Color(0xFF6C5CE7),
      accent: Color(0xFFFF7675),
      font: BrandFont.plusJakartaSans,
      radius: 28,
    ),
    providers: [
      BlocProvider<CollectionCubit<Person>>(
        lazy: false,
        create: (_) => _collection('/people', personFromJson, personToJson),
      ),
      BlocProvider<CollectionCubit<Group>>(
        lazy: false,
        create: (_) => _collection('/groups', groupFromJson, groupToJson),
      ),
      BlocProvider<CollectionCubit<Expense>>(
        lazy: false,
        create: (_) => _collection('/expenses', expenseFromJson, expenseToJson),
      ),
      BlocProvider<CollectionCubit<Payment>>(
        lazy: false,
        create: (_) => _collection('/payments', paymentFromJson, paymentToJson),
      ),
      BlocProvider<CollectionCubit<Comment>>(
        lazy: false,
        create: (_) => _collection('/comments', commentFromJson, commentToJson),
      ),
      BlocProvider<CollectionCubit<RepeatingExpense>>(
        lazy: false,
        create: (_) =>
            _collection('/repeating', repeatingFromJson, repeatingToJson),
      ),
      BlocProvider<RepeatingCubit>(
        lazy: false,
        create: (context) => RepeatingCubit(
          context.read<CollectionCubit<Expense>>(),
          context.read<CollectionCubit<RepeatingExpense>>(),
        ),
      ),
      BlocProvider<PreferencesCubit>(create: (_) => PreferencesCubit(services)),
      BlocProvider<RemindersCubit>(create: (_) => RemindersCubit(services)),
      BlocProvider<ActivitySeenCubit>(
        create: (_) => ActivitySeenCubit(services),
      ),
    ],
    intro: const [
      IntroSlide(
        icon: Icons.call_split_rounded,
        title: 'Every bill, fairly cut',
        body:
            'Split equally, by percent, by parts or item by item, right down '
            'to the last cent.',
        artwork: SplitBillArtwork(),
      ),
      IntroSlide(
        icon: Icons.handshake_outlined,
        title: 'Fewer payments, fewer talks',
        body:
            'Splitly combines who owes whom into the shortest list that '
            'settles everyone.',
        artwork: SimplifyArtwork(),
      ),
      IntroSlide(
        icon: Icons.waving_hand_outlined,
        title: 'Nudge without the awkward',
        body:
            'Get a kind reminder to send, at most once a day. Friendships '
            'come first.',
      ),
    ],
    requiresAccount: true,
    authArtwork: const SplitlyAuthArtwork(),
    home: const AppShell(
      tabs: [
        ShellTab(
          label: 'Groups',
          icon: Icons.groups_outlined,
          selectedIcon: Icons.groups_rounded,
          page: GroupsPage(),
        ),
        ShellTab(
          label: 'Friends',
          icon: Icons.person_outline_rounded,
          selectedIcon: Icons.person_rounded,
          page: FriendsPage(),
        ),
        ShellTab(
          label: 'Activity',
          icon: Icons.bolt_outlined,
          selectedIcon: Icons.bolt_rounded,
          page: ActivityPage(),
          badge: unreadActivity,
        ),
        ShellTab(
          label: 'Insights',
          icon: Icons.insights_rounded,
          page: InsightsPage(),
        ),
      ],
    ),
  );
}
