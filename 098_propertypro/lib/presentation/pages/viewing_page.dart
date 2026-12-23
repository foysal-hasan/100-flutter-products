import 'package:propertypro/core/core.dart';

import '../../domain/viewing.dart';
import '../market_scope.dart';
import '../widgets/home_card.dart';
import '../widgets/money_widgets.dart';
import '../widgets/tone.dart';
import 'viewing_form_page.dart';

class ViewingPage extends StatelessWidget {
  const ViewingPage({super.key, required this.id});

  final String id;

  void _setStatus(
    BuildContext context,
    Viewing v,
    ViewingStatus status,
    String text, {
    required String actor,
  }) => context.updateWithUndo<Viewing>(
    v.copyWith(status: status).logged(DateTime.now(), actor, text),
    v,
    'Viewing ${status.label.toLowerCase()}',
  );

  @override
  Widget build(BuildContext context) {
    final market = Market.watch(context);
    final v = market.viewings.where((v) => v.id == id).firstOrNull;
    if (v == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.event_busy_outlined,
          title: 'Viewing not found',
        ),
      );
    }
    final home = market.home(v.propertyId);
    final agency = market.prefs.isAgency;
    final now = DateTime.now();
    final past = !v.at.isAfter(now);
    return Scaffold(
      appBar: AppBar(title: const Text('Viewing')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 6,
              children: [
                Pill(
                  past && v.status == ViewingStatus.confirmed
                      ? 'Done'
                      : v.status.label,
                  color: context.tone(v.status.color),
                ),
                Text(
                  '${Fmt.weekday(v.at)}, ${Fmt.time(v.at)}',
                  style: context.text.headlineSmall,
                ),
                Text(
                  '${v.isVideo ? 'Video tour' : 'In person'} with '
                  '${market.agent(v.agentId)?.name ?? 'the agency'}',
                ),
                if (agency)
                  Text('Visitor: ${v.isMine ? market.myName : v.visitor}'),
              ],
            ),
          ),
          const SizedBox(height: Gap.md),
          if (home != null) HomeRow(home),
          const SizedBox(height: Gap.md),
          if (v.isLive && !past)
            if (agency)
              Row(
                spacing: Gap.md,
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _setStatus(
                        context,
                        v,
                        ViewingStatus.declined,
                        'declined the time',
                        actor: market.myName,
                      ),
                      child: const Text('Decline'),
                    ),
                  ),
                  Expanded(
                    child: FilledButton(
                      onPressed: v.status == ViewingStatus.confirmed
                          ? null
                          : () => _setStatus(
                              context,
                              v,
                              ViewingStatus.confirmed,
                              'confirmed the viewing',
                              actor: market.myName,
                            ),
                      child: Text(
                        v.status == ViewingStatus.confirmed
                            ? 'Confirmed'
                            : 'Confirm',
                      ),
                    ),
                  ),
                ],
              )
            else
              Row(
                spacing: Gap.md,
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _setStatus(
                        context,
                        v,
                        ViewingStatus.cancelled,
                        'cancelled',
                        actor: 'You',
                      ),
                      child: const Text('Cancel'),
                    ),
                  ),
                  Expanded(
                    child: FilledButton(
                      onPressed: home == null
                          ? null
                          : () => context.push<void>(
                              ViewingFormPage(home: home, viewing: v),
                            ),
                      child: const Text('Move'),
                    ),
                  ),
                ],
              ),
          if (v.isMine &&
              !agency &&
              v.status == ViewingStatus.confirmed &&
              past) ...[
            const SectionHeader('What did you think?'),
            _Feedback(v, key: ValueKey(v.id)),
          ] else if (v.stars > 0) ...[
            const SectionHeader('Buyer feedback'),
            RatingStars(v.stars.toDouble(), size: 22),
            if (v.feedback.isNotEmpty) Text(v.feedback),
          ],
          const SectionHeader('History'),
          EventLog(v.events, myName: market.myName),
        ],
      ),
    );
  }
}

class _Feedback extends StatefulWidget {
  const _Feedback(this.viewing, {super.key});

  final Viewing viewing;

  @override
  State<_Feedback> createState() => _FeedbackState();
}

class _FeedbackState extends State<_Feedback> {
  late int _stars = widget.viewing.stars;
  late final _text = TextEditingController(text: widget.viewing.feedback);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _save() {
    FocusScope.of(context).unfocus();
    context.read<CollectionCubit<Viewing>>().update(
      widget.viewing
          .copyWith(stars: _stars, feedback: _text.text.trim())
          .logged(DateTime.now(), 'You', 'rated the home $_stars of 5'),
    );
    context.toast('Feedback saved');
  }

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Gap.lg,
      children: [
        Center(
          child: RatingStars(
            _stars.toDouble(),
            size: 40,
            onChanged: (s) => setState(() => _stars = s),
          ),
        ),
        TextField(
          controller: _text,
          minLines: 2,
          maxLines: 5,
          decoration: const InputDecoration(
            labelText: 'What stood out?',
            alignLabelWithHint: true,
          ),
        ),
        FilledButton(
          onPressed: _stars == 0 ? null : _save,
          child: const Text('Save feedback'),
        ),
      ],
    ),
  );
}
