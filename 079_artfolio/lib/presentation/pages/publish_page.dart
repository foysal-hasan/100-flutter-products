import 'package:artfolio/core/core.dart';

import '../../domain/gallery.dart';
import '../cubits/gallery_actions.dart';
import '../cubits/gallery_prefs.dart';
import '../cubits/studio_cubit.dart';
import '../widgets/art_canvas.dart';
import 'artwork_page.dart';

/// Names the canvas, optionally enters a challenge, then publishes or drafts.
class PublishPage extends StatefulWidget {
  const PublishPage({super.key});

  @override
  State<PublishPage> createState() => _PublishPageState();
}

class _PublishPageState extends State<PublishPage> {
  final _form = GlobalKey<FormState>();
  late final StudioState _studio = context.read<StudioCubit>().state;
  late final _title = TextEditingController(text: _studio.editing?.title);
  late final _statement = TextEditingController(
    text: _studio.editing?.statement,
  );
  late bool _isDraft =
      _studio.editing?.isDraft ??
      context.read<GalleryPrefsCubit>().state.saveAsDraft;
  late String? _challengeId = _studio.challengeId;

  @override
  void dispose() {
    _title.dispose();
    _statement.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final works = context.read<CollectionCubit<Artwork>>();
    final editing = _studio.editing;
    final challenge = context.read<CollectionCubit<Challenge>>().byId(
      _challengeId ?? '',
    );
    final isEntry =
        !_isDraft &&
        challenge != null &&
        (challenge.id == editing?.challengeId ||
            challenge.isOpen(DateTime.now())) &&
        challenge.problem(_studio.recipe) == null;
    final challengeId = isEntry ? challenge.id : null;
    final work = editing == null
        ? Artwork(
            id: newId(),
            title: _title.text.trim(),
            artistId: meId,
            recipe: _studio.recipe,
            createdAt: DateTime.now(),
            statement: _statement.text.trim(),
            isDraft: _isDraft,
            parentId: _studio.parentId,
            challengeId: challengeId,
          )
        : editing.copyWith(
            title: _title.text.trim(),
            statement: _statement.text.trim(),
            recipe: _studio.recipe,
            isDraft: _isDraft,
            challengeId: () => challengeId,
          );
    editing == null ? works.add(work) : works.update(work);
    context.read<StudioCubit>().detach();
    context.toast(
      _isDraft
          ? 'Draft saved to your profile'
          : editing == null
          ? 'Published'
          : 'Changes published',
    );
    Navigator.of(context).pushAndRemoveUntil<void>(
      MaterialPageRoute(builder: (_) => ArtworkPage(id: work.id)),
      (route) => route.isFirst,
    );
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final gallery = context.watchGallery();
    final open = gallery.challenges.where((c) => c.isOpen(now)).toList();
    final parent = gallery.artwork(_studio.parentId);
    return Scaffold(
      appBar: AppBar(
        title: Text(_studio.editing == null ? 'Finish' : 'Save changes'),
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          children: [
            Center(
              child: SizedBox(
                width: 210,
                height: 247,
                child: ArtCanvas(_studio.recipe),
              ),
            ),
            if (parent != null) ...[
              const SizedBox(height: 12),
              Text(
                'Credits ${parent.title} by '
                '${gallery.artistName(parent.artistId)}',
                textAlign: TextAlign.center,
                style: context.text.bodyMedium?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: 22),
            TextFormField(
              controller: _title,
              maxLength: 40,
              textCapitalization: TextCapitalization.sentences,
              validator: Validators.required,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _statement,
              maxLength: 240,
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Statement (optional)',
              ),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Keep as draft'),
              subtitle: const Text('Only you can see drafts'),
              value: _isDraft,
              onChanged: (v) => setState(() => _isDraft = v),
            ),
            if (!_isDraft && open.isNotEmpty) ...[
              const SectionHeader('Enter a challenge'),
              for (final challenge in open)
                _ChallengeOption(
                  challenge: challenge,
                  problem: challenge.problem(_studio.recipe),
                  isSelected: _challengeId == challenge.id,
                  onChanged: (v) =>
                      setState(() => _challengeId = v ? challenge.id : null),
                ),
            ],
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _save,
              child: Text(_isDraft ? 'Save draft' : 'Publish'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChallengeOption extends StatelessWidget {
  const _ChallengeOption({
    required this.challenge,
    required this.problem,
    required this.isSelected,
    required this.onChanged,
  });

  final Challenge challenge;
  final String? problem;
  final bool isSelected;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => CheckboxListTile(
    contentPadding: EdgeInsets.zero,
    title: Text(challenge.title),
    subtitle: Text(
      problem ?? 'Closes ${Fmt.weekday(challenge.endsAt)}',
      style: TextStyle(color: problem == null ? null : context.colors.tertiary),
    ),
    value: isSelected && problem == null,
    onChanged: problem == null ? (v) => onChanged(v ?? false) : null,
  );
}
