import 'package:podwave/core/core.dart';

import '../../domain/library.dart';
import '../../domain/podcast.dart';
import '../../domain/smart_playlist.dart';
import '../listener_context.dart';

/// Creates or edits playlist rules with a live match count.
class PlaylistEditorPage extends StatefulWidget {
  const PlaylistEditorPage({super.key, this.existing});

  final SmartPlaylist? existing;

  @override
  State<PlaylistEditorPage> createState() => _PlaylistEditorPageState();
}

class _PlaylistEditorPageState extends State<PlaylistEditorPage> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.existing?.name);
  late bool _unplayed = widget.existing?.unplayedOnly ?? true;
  late bool _starred = widget.existing?.starredOnly ?? false;
  late bool _downloaded = widget.existing?.downloadedOnly ?? false;
  late int? _maxMinutes = widget.existing?.maxMinutes;
  late int? _withinDays = widget.existing?.withinDays;
  late final Set<String> _shows = {...?widget.existing?.showIds};
  late EpisodeSort _sort = widget.existing?.sort ?? EpisodeSort.newest;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  SmartPlaylist _build(String id) => SmartPlaylist(
    id: id,
    name: _name.text.trim(),
    unplayedOnly: _unplayed,
    starredOnly: _starred,
    downloadedOnly: _downloaded,
    maxMinutes: _maxMinutes,
    withinDays: _withinDays,
    showIds: {..._shows},
    sort: _sort,
  );

  void _save() {
    if (!_form.currentState!.validate()) return;
    final cubit = context.store<SmartPlaylist>();
    final existing = widget.existing;
    existing == null
        ? cubit.add(_build(newId()))
        : cubit.update(_build(existing.id));
    context.pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final matches = _build('preview').resolve(context.library).length;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existing == null ? 'New playlist' : 'Edit rules'),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: FilledButton(
            onPressed: _save,
            child: Text('Save, $matches match now'),
          ),
        ),
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.sentences,
              validator: (v) => SmartPlaylist.validateName(
                v,
                context.store<SmartPlaylist>().items,
                widget.existing?.id,
              ),
              decoration: const InputDecoration(
                labelText: 'Name',
                hintText: 'Washing up',
              ),
            ),
            const SizedBox(height: Gap.lg),
            Card(
              child: Column(
                children: [
                  SwitchListTile(
                    title: const Text('Unplayed only'),
                    value: _unplayed,
                    onChanged: (v) => setState(() => _unplayed = v),
                  ),
                  SwitchListTile(
                    title: const Text('Starred only'),
                    value: _starred,
                    onChanged: (v) => setState(() => _starred = v),
                  ),
                  SwitchListTile(
                    title: const Text('Downloaded only'),
                    value: _downloaded,
                    onChanged: (v) => setState(() => _downloaded = v),
                  ),
                ],
              ),
            ),
            const SectionHeader('Length'),
            ChoiceChips<int?>(
              values: const [null, 20, 30, 35, 45],
              selected: _maxMinutes,
              labelOf: (m) => m == null ? 'Any' : 'Under $m min',
              onSelected: (m) => setState(() => _maxMinutes = m),
            ),
            const SectionHeader('Published'),
            ChoiceChips<int?>(
              values: const [null, 3, 7, 14, 30],
              selected: _withinDays,
              labelOf: (d) => d == null ? 'Any time' : 'Last $d days',
              onSelected: (d) => setState(() => _withinDays = d),
            ),
            const SectionHeader('Order'),
            ChoiceChips<EpisodeSort>(
              values: EpisodeSort.values,
              selected: _sort,
              labelOf: (s) => s.label,
              onSelected: (s) => setState(() => _sort = s),
            ),
            const SectionHeader('Shows'),
            Text(
              _shows.isEmpty
                  ? 'All shows you follow. Pick some to narrow it down.'
                  : '${_shows.length} selected',
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: Gap.sm),
            Wrap(
              spacing: Gap.sm,
              runSpacing: Gap.sm,
              children: [
                for (final show in context.all<Show>())
                  FilterChip(
                    label: Text(
                      show.title,
                      style: TextStyle(
                        color: _shows.contains(show.id)
                            ? context.colors.onPrimary
                            : context.colors.onSurface,
                      ),
                    ),
                    selected: _shows.contains(show.id),
                    onSelected: (selected) => setState(
                      () => selected
                          ? _shows.add(show.id)
                          : _shows.remove(show.id),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
