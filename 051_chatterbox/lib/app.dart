import 'package:chatterbox/core/core.dart';

import 'data/mappers.dart';
import 'data/safety_mapper.dart';
import 'domain/contact.dart';
import 'domain/conversation.dart';
import 'domain/scheduled_message.dart';
import 'presentation/cubits/chat_settings_cubit.dart';
import 'presentation/cubits/messenger_cubit.dart';
import 'presentation/cubits/scheduler_cubit.dart';
import 'presentation/pages/activity_page.dart';
import 'presentation/pages/chats_page.dart';
import 'presentation/pages/people_page.dart';
import 'presentation/pages/you_page.dart';
import 'presentation/safety/safety_cubit.dart';
import 'presentation/widgets/bubble_artwork.dart';

class ChatterboxApp extends StatelessWidget {
  const ChatterboxApp({super.key, required this.services});

  final AppServices services;

  RestRepository<T> _repository<T extends Entity>(
    String path,
    T Function(Json json) fromJson,
    Json Function(T item) toJson,
  ) => RestRepository<T>(
    api: services.api,
    path: path,
    fromJson: fromJson,
    toJson: toJson,
  );

  @override
  Widget build(BuildContext context) => BrandedApp(
    services: services,
    title: 'Chatterbox',
    brand: const Brand(
      color: Color(0xFF2563EB),
      accent: Color(0xFF10B981),
      font: BrandFont.plusJakartaSans,
      radius: 20,
    ),
    providers: [
      BlocProvider<ChatSettingsCubit>(
        create: (_) => ChatSettingsCubit(services),
      ),
      BlocProvider<SafetyCubit>(
        create: (_) =>
            SafetyCubit(_repository('/safety', safetyFromJson, safetyToJson)),
      ),
      BlocProvider<CollectionCubit<Contact>>(
        lazy: false,
        create: (_) => CollectionCubit<Contact>(
          _repository('/contacts', contactFromJson, contactToJson),
        ),
      ),
      BlocProvider<MessengerCubit>(
        create: (context) => MessengerCubit(
          _repository<Conversation>(
            '/conversations',
            conversationFromJson,
            conversationToJson,
          ),
          settings: context.read<ChatSettingsCubit>(),
          safety: context.read<SafetyCubit>(),
        ),
      ),
      BlocProvider<SchedulerCubit>(
        lazy: false,
        create: (context) => SchedulerCubit(
          _repository<ScheduledMessage>(
            '/scheduled',
            scheduledFromJson,
            scheduledToJson,
          ),
          context.read<MessengerCubit>(),
        ),
      ),
    ],
    intro: const [
      IntroSlide(
        icon: Icons.forum_rounded,
        title: 'Plans, settled in the chat',
        body:
            'Ask, vote and decide in one place. Polls, places and photos sit '
            'right next to the conversation.',
        artwork: BubbleArtwork(),
      ),
      IntroSlide(
        icon: Icons.schedule_send_rounded,
        title: 'Say it at the right time',
        body:
            'Write now and send later, or let messages disappear on their own.',
      ),
      IntroSlide(
        icon: Icons.shield_rounded,
        title: 'You choose who gets in',
        body:
            'Strangers land in requests first. Mute, block or report in two '
            'taps, and nobody is told.',
      ),
    ],
    requiresAccount: true,
    authArtwork: const BubbleArtwork(compact: true),
    home: AppShell(
      tabs: [
        ShellTab(
          label: 'Chats',
          icon: Icons.chat_bubble_outline_rounded,
          selectedIcon: Icons.chat_bubble_rounded,
          page: const ChatsPage(),
          badge: _unreadChats,
        ),
        const ShellTab(
          label: 'People',
          icon: Icons.people_outline_rounded,
          selectedIcon: Icons.people_rounded,
          page: PeoplePage(),
        ),
        const ShellTab(
          label: 'Activity',
          icon: Icons.notifications_none_rounded,
          selectedIcon: Icons.notifications_rounded,
          page: ActivityPage(),
          badge: unseenActivity,
        ),
        const ShellTab(
          label: 'You',
          icon: Icons.person_outline_rounded,
          selectedIcon: Icons.person_rounded,
          page: YouPage(),
        ),
      ],
    ),
  );

  /// Chats with news, leaving out muted and archived ones.
  static int _unreadChats(BuildContext context) {
    final safety = context.watch<SafetyCubit>();
    return context
        .watch<MessengerCubit>()
        .items
        .where(
          (c) =>
              c.needsAttention &&
              !c.isArchived &&
              !c.isRequest &&
              !safety.isMuted(c.id),
        )
        .length;
  }
}
