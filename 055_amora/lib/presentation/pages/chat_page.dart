import 'package:amora/core/core.dart';

import '../../domain/compatibility.dart';
import '../../domain/message_risk.dart';
import '../../domain/profile.dart';
import '../cubits/amora_settings_cubit.dart';
import '../cubits/people_cubit.dart';
import '../safety/report_page.dart';
import '../safety/safety_actions.dart';
import '../safety/safety_cubit.dart';
import '../widgets/chat_bubble.dart';
import '../widgets/lookups.dart';
import '../widgets/people_view.dart';
import '../widgets/portrait_view.dart';
import 'plan_date_page.dart';
import 'profile_page.dart';

class ChatPage extends StatefulWidget {
  const ChatPage({super.key, required this.id, this.draft = ''});

  final String id;
  final String draft;

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  late final _input = TextEditingController(text: widget.draft);

  @override
  void initState() {
    super.initState();
    context.read<PeopleCubit>().markRead(widget.id);
  }

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _input.text;
    if (text.trim().isEmpty) return;
    final people = context.read<PeopleCubit>();
    final guards = context.read<AmoraSettingsCubit>().state.guardsMessages;
    final risk = guards ? riskOf(text) : null;
    if (risk != null) {
      final isSure = await context.confirm(
        title: '${risk.title}?',
        message: risk.advice,
        action: 'Send anyway',
      );
      if (!isSure) return;
    }
    people.send(widget.id, text);
    _input.clear();
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AmoraSettingsCubit>().state;
    final safety = context.watch<SafetyCubit>();
    return BlocListener<PeopleCubit, CollectionState<Profile>>(
      listener: (context, _) => context.read<PeopleCubit>().markRead(widget.id),
      child: PeopleView(
        builder: (context, all) {
          final person = all.where((p) => p.id == widget.id).firstOrNull;
          if (person == null ||
              !person.isMatch ||
              safety.isBlocked(person.id)) {
            return Scaffold(
              appBar: AppBar(),
              body: const EmptyState(
                icon: Icons.lock_outline_rounded,
                title: 'This chat is closed',
                message: 'You are no longer matched.',
              ),
            );
          }
          final messages = person.messages.reversed.toList();
          return Scaffold(
            appBar: AppBar(
              titleSpacing: 0,
              title: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => context.push<void>(ProfilePage(id: person.id)),
                child: Row(
                  spacing: 12,
                  children: [
                    PortraitAvatar(person.portrait, size: 40),
                    Flexible(
                      child: Text(
                        person.firstName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                IconButton(
                  tooltip: 'Plan a date',
                  onPressed: () =>
                      context.push<void>(PlanDatePage(personId: person.id)),
                  icon: const Icon(Icons.event_rounded),
                ),
                _ChatMenu(person),
                const SizedBox(width: 8),
              ],
            ),
            body: Column(
              children: [
                Expanded(
                  child: messages.isEmpty
                      ? _Hello(person)
                      : ListView.builder(
                          reverse: true,
                          padding: const EdgeInsets.all(16),
                          itemCount: messages.length,
                          itemBuilder: (_, i) => ChatBubble(
                            person: person,
                            line: messages[i],
                            showsRisk: settings.guardsMessages,
                          ),
                        ),
                ),
                if (messages.length < 2 && settings.suggestsOpeners)
                  _Openers(
                    person,
                    onPicked: (text) => setState(() => _input.text = text),
                  ),
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 12, 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      spacing: 8,
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _input,
                            minLines: 1,
                            maxLines: 5,
                            maxLength: 500,
                            textCapitalization: TextCapitalization.sentences,
                            decoration: InputDecoration(
                              hintText: 'Write to ${person.firstName}',
                              counterText: '',
                            ),
                          ),
                        ),
                        IconButton.filled(
                          tooltip: 'Send',
                          onPressed: _send,
                          icon: const Icon(Icons.arrow_upward_rounded),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Hello extends StatelessWidget {
  const _Hello(this.person);

  final Profile person;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          PortraitAvatar(person.portrait, size: 132),
          const SizedBox(height: 18),
          Text(
            'You matched with ${person.firstName}',
            textAlign: TextAlign.center,
            style: context.text.titleLarge,
          ),
          const SizedBox(height: 4),
          Text(
            Fmt.ago(person.matchedAt!),
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    ),
  );
}

class _Openers extends StatelessWidget {
  const _Openers(this.person, {required this.onPicked});

  final Profile person;
  final ValueChanged<String> onPicked;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 48,
    child: ListView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      children: [
        for (final opener in openers(context.watchMe(), person))
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ActionChip(
              label: Text(opener),
              onPressed: () => onPicked(opener),
            ),
          ),
      ],
    ),
  );
}

class _ChatMenu extends StatelessWidget {
  const _ChatMenu(this.person);

  final Profile person;

  @override
  Widget build(BuildContext context) => PopupMenuButton<VoidCallback>(
    tooltip: 'Chat options',
    onSelected: (run) => run(),
    itemBuilder: (_) => [
      PopupMenuItem(
        value: () {
          final safety = context.read<SafetyCubit>();
          safety.isMuted(person.id)
              ? safety.unmute(person.id)
              : showMuteSheet(context, person.id, person.firstName);
        },
        child: Text(
          context.read<SafetyCubit>().isMuted(person.id) ? 'Unmute' : 'Mute',
        ),
      ),
      PopupMenuItem(
        value: () async {
          final navigator = Navigator.of(context);
          if (await unmatchPerson(context, person)) navigator.pop();
        },
        child: const Text('Unmatch'),
      ),
      PopupMenuItem(
        value: () => context.push<void>(
          ReportPage(
            targetId: person.id,
            targetName: person.firstName,
            quote: person.messages.where((m) => !m.isMine).lastOrNull?.text,
            blockId: person.id,
            blockName: person.firstName,
          ),
        ),
        child: const Text('Report'),
      ),
      PopupMenuItem(
        value: () async {
          final navigator = Navigator.of(context);
          if (await blockPerson(context, person)) navigator.pop();
        },
        child: const Text('Block'),
      ),
    ],
    icon: const Icon(Icons.more_horiz_rounded),
  );
}
