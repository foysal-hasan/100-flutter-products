import 'package:petpals/core/core.dart';

import '../../domain/people.dart';
import '../../domain/pet_view.dart';
import '../pet_actions.dart';
import '../pet_scope.dart';
import '../widgets/pet_portrait.dart';
import '../widgets/report_sheet.dart';
import '../widgets/tip_tile.dart';
import 'edit_alert_page.dart';
import 'member_page.dart';
import 'nearby_page.dart';

class AlertPage extends StatefulWidget {
  const AlertPage({super.key, required this.alertId});

  final String alertId;

  @override
  State<AlertPage> createState() => _AlertPageState();
}

class _AlertPageState extends State<AlertPage> {
  final _input = TextEditingController();

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _send() {
    final text = _input.text.trim();
    if (text.isEmpty) return;
    context.read<CollectionCubit<Sighting>>().add(
      Sighting(
        id: newId(),
        alertId: widget.alertId,
        authorId: context.meId,
        text: text,
        at: DateTime.now(),
      ),
    );
    _input.clear();
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final view = context.watchPets();
    final alert = view.alerts.where((a) => a.id == widget.alertId).firstOrNull;
    if (alert == null || view.isReported(widget.alertId)) {
      return Scaffold(
        appBar: AppBar(),
        body: EmptyState(
          icon: Icons.visibility_off_rounded,
          title: alert == null ? 'Alert not found' : 'You reported this',
          message: alert == null
              ? 'It may have been deleted.'
              : 'It stays hidden for you while we check it.',
        ),
      );
    }
    final isMine = alert.authorId == view.meId;
    final author = view.member(alert.authorId);
    final tips = view.sightingsOf(alert.id);
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: 'Copy poster text',
            onPressed: () => context.copyText(
              posterText(
                alert,
                isMine
                    ? '${context.myName}, ${view.home.phone}'
                    : '${context.nameOf(view, alert.authorId)} in PetPals',
              ),
              'Poster text copied',
            ),
            icon: const Icon(Icons.ios_share_rounded),
          ),
          if (isMine)
            IconButton(
              tooltip: 'Edit alert',
              onPressed: () =>
                  context.push<void>(EditAlertPage(editing: alert)),
              icon: const Icon(Icons.edit_outlined),
            )
          else
            _AlertMenu(alert: alert, author: author, view: view),
          const SizedBox(width: Gap.xs),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        children: [
          SizedBox(
            height: 210,
            child: PetFace(
              species: alert.species,
              color: alert.color,
              label: alert.title,
              seed: alert.title.length,
              radius: 32,
            ),
          ),
          const SizedBox(height: Gap.lg),
          Align(alignment: Alignment.centerLeft, child: AlertPill(alert)),
          const SizedBox(height: Gap.sm),
          Text(alert.title, style: context.text.headlineMedium),
          const SizedBox(height: Gap.md),
          Text(
            alert.details,
            style: context.text.bodyLarge?.copyWith(height: 1.55),
          ),
          const SizedBox(height: Gap.lg),
          _Facts(alert: alert, view: view),
          if (isMine && alert.isActive) ...[
            const SizedBox(height: Gap.lg),
            FilledButton.icon(
              onPressed: () => context.resolveAlert(alert),
              icon: const Icon(Icons.favorite_rounded),
              label: Text(alert.isLost ? 'Found, back home' : 'Family found'),
            ),
          ],
          SectionHeader(tips.isEmpty ? 'Tips' : 'Tips (${tips.length})'),
          if (alert.isActive)
            TextField(
              controller: _input,
              minLines: 1,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText: 'What did you see, and where?',
                suffixIcon: IconButton(
                  tooltip: 'Send tip',
                  onPressed: _send,
                  icon: const Icon(Icons.send_rounded),
                ),
              ),
            ),
          const SizedBox(height: Gap.lg),
          for (final s in tips)
            TipTile(key: ValueKey(s.id), sighting: s, view: view),
        ],
      ),
    );
  }
}

class _Facts extends StatelessWidget {
  const _Facts({required this.alert, required this.view});

  final PetAlert alert;
  final PetView view;

  @override
  Widget build(BuildContext context) {
    final isMine = alert.authorId == view.meId;
    return Card(
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.place_outlined),
            title: Text(alert.place),
            subtitle: isMine
                ? null
                : Text('${alert.distanceKm.toStringAsFixed(1)} km from you'),
          ),
          const Divider(indent: 16),
          ListTile(
            leading: const Icon(Icons.schedule_rounded),
            title: Text(
              '${alert.isLost ? 'Last seen' : 'Found'} ${Fmt.weekday(alert.at)}, ${Fmt.time(alert.at)}',
            ),
          ),
          const Divider(indent: 16),
          ListTile(
            leading: Avatar(context.nameOf(view, alert.authorId), size: 28),
            title: Text(isMine ? 'You' : context.nameOf(view, alert.authorId)),
            trailing: isMine ? null : const Icon(Icons.chevron_right_rounded),
            onTap: isMine
                ? null
                : () =>
                      context.push<void>(MemberPage(memberId: alert.authorId)),
          ),
        ],
      ),
    );
  }
}

class _AlertMenu extends StatelessWidget {
  const _AlertMenu({
    required this.alert,
    required this.author,
    required this.view,
  });

  final PetAlert alert;
  final Member? author;
  final PetView view;

  @override
  Widget build(BuildContext context) => PopupMenuButton<VoidCallback>(
    tooltip: 'Alert options',
    onSelected: (run) => run(),
    itemBuilder: (_) => [
      PopupMenuItem(
        value: () => showReportSheet(
          context,
          target: ReportTarget.alert,
          targetId: alert.id,
        ),
        child: const Text('Report alert'),
      ),
      if (author case final member?) ...[
        PopupMenuItem(
          value: () => context.setBond(
            member,
            BondKind.mute,
            on: !view.isMuted(member.id),
          ),
          child: Text(
            '${view.isMuted(member.id) ? 'Unmute' : 'Mute'} ${member.name}',
          ),
        ),
        if (!view.isBlocked(member.id))
          PopupMenuItem(
            value: () => context.confirmBlock(member),
            child: Text('Block ${member.name}'),
          ),
      ],
    ],
  );
}
