import 'package:snapgrid/core/core.dart';

import '../../domain/photo.dart';
import '../../domain/post.dart';
import '../cubits/snap_settings_cubit.dart';
import '../cubits/stories_cubit.dart';
import '../widgets/library_tile.dart';
import '../widgets/look_editor.dart';
import '../widgets/photo_view.dart';
import 'post_form_page.dart';

/// Pictures of the built-in demo library.
const _library = [
  Photo(scene: Scene.peaks, light: Light.dusk, seed: 11),
  Photo(scene: Scene.lake, light: Light.dawn, seed: 12),
  Photo(scene: Scene.city, light: Light.night, seed: 13),
  Photo(scene: Scene.ocean, light: Light.dusk, seed: 14),
  Photo(scene: Scene.forest, light: Light.mist, seed: 15),
  Photo(scene: Scene.dunes, light: Light.dawn, seed: 16),
  Photo(scene: Scene.peaks, light: Light.night, seed: 17),
  Photo(scene: Scene.city, light: Light.dusk, seed: 18),
  Photo(scene: Scene.lake, light: Light.mist, seed: 19),
  Photo(scene: Scene.ocean, light: Light.day, seed: 20),
  Photo(scene: Scene.dunes, light: Light.night, seed: 21),
  Photo(scene: Scene.forest, light: Light.day, seed: 22),
];

enum _Tool {
  library('Library'),
  looks('Looks'),
  adjust('Adjust');

  const _Tool(this.label);

  final String label;
}

/// Picks and edits photos for a post, a draft or a story.
class StudioPage extends StatefulWidget {
  const StudioPage({super.key, this.draft, this.forStory = false});

  final Post? draft;
  final bool forStory;

  @override
  State<StudioPage> createState() => _StudioPageState();
}

class _StudioPageState extends State<StudioPage> {
  late final _photos = [...?widget.draft?.photos];
  var _tool = _Tool.library;
  int _index = 0;

  Photo? get _current => _photos.elementAtOrNull(_index);

  int get _limit => widget.forStory ? 1 : Post.maxPhotos;

  /// Same picture, whatever its edit.
  int _find(Photo photo) =>
      _photos.indexWhere((p) => p.withLook(photo.look) == photo);

  void _toggle(Photo photo) {
    final at = _find(photo);
    if (at < 0 && _photos.length >= _limit && _limit > 1) {
      context.toast('A post holds up to $_limit photos');
      return;
    }
    setState(() {
      if (at >= 0) {
        _photos.removeAt(at);
      } else {
        if (_limit == 1) _photos.clear();
        _photos.add(photo);
      }
      _index = _photos.isEmpty ? 0 : _photos.length - 1;
      if (_photos.isEmpty) _tool = _Tool.library;
    });
  }

  void _setLook(Look look) =>
      setState(() => _photos[_index] = _current!.withLook(look));

  Future<void> _next() async {
    if (!widget.forStory) {
      await context.push<void>(
        PostFormPage(photos: [..._photos], draft: widget.draft),
      );
      return;
    }
    final stories = context.read<StoriesCubit>();
    final result = await context.sheet<(String, Audience)>(
      (_) => const _StorySheet(),
    );
    if (result == null || !mounted) return;
    final photo = _current!;
    context
      ..pop()
      ..toast('Added to your story');
    await stories.share(photo, result.$1, result.$2);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.forStory ? 'New story' : 'New post'),
      actions: [
        TextButton(
          onPressed: _photos.isEmpty ? null : _next,
          child: const Text('Next'),
        ),
        const SizedBox(width: 8),
      ],
    ),
    body: Column(
      children: [
        Expanded(
          flex: 5,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(26),
              child: _current == null
                  ? ColoredBox(
                      color: context.colors.primary.withValues(alpha: 0.08),
                      child: const Center(
                        child: Text('Pick a photo from the library'),
                      ),
                    )
                  : PhotoView(_current!, label: 'Preview'),
            ),
          ),
        ),
        if (_photos.length > 1)
          SizedBox(
            height: 58,
            child: ReorderableListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _photos.length,
              onReorderItem: (from, to) => setState(() {
                _photos.insert(to, _photos.removeAt(from));
                _index = to;
              }),
              itemBuilder: (_, i) => Padding(
                key: ValueKey(_photos[i].withLook(const Look())),
                padding: const EdgeInsets.only(right: 8, bottom: 8),
                child: GestureDetector(
                  onTap: () => setState(() => _index = i),
                  child: Container(
                    width: 50,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        width: 2.5,
                        color: i == _index
                            ? context.colors.primary
                            : Colors.transparent,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: PhotoView(_photos[i], label: 'Photo ${i + 1}'),
                  ),
                ),
              ),
            ),
          ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SizedBox(
            width: double.infinity,
            child: SegmentedButton<_Tool>(
              showSelectedIcon: false,
              segments: [
                for (final tool in _Tool.values)
                  ButtonSegment(
                    value: tool,
                    label: Text(tool.label),
                    enabled: tool == _Tool.library || _current != null,
                  ),
              ],
              selected: {_tool},
              onSelectionChanged: (s) => setState(() => _tool = s.first),
            ),
          ),
        ),
        Expanded(
          flex: 4,
          child: switch (_tool) {
            _Tool.library => GridView.count(
              padding: const EdgeInsets.all(16),
              crossAxisCount: 4,
              mainAxisSpacing: 6,
              crossAxisSpacing: 6,
              children: [
                for (final photo in _library)
                  LibraryTile(
                    photo: photo,
                    position: _find(photo),
                    onTap: () => _toggle(photo),
                  ),
              ],
            ),
            _Tool.looks => LookPresets(photo: _current!, onChanged: _setLook),
            _Tool.adjust => LookSliders(
              look: _current!.look,
              onChanged: _setLook,
            ),
          },
        ),
      ],
    ),
  );
}

class _StorySheet extends StatefulWidget {
  const _StorySheet();

  @override
  State<_StorySheet> createState() => _StorySheetState();
}

class _StorySheetState extends State<_StorySheet> {
  final _text = TextEditingController();
  late var _audience = context.read<SnapSettingsCubit>().state.audience;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 14,
    children: [
      Text('Share to your story', style: context.text.titleLarge),
      TextField(
        controller: _text,
        maxLength: 80,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(labelText: 'Text (optional)'),
      ),
      AudiencePicker(
        value: _audience,
        onChanged: (a) => setState(() => _audience = a),
      ),
      FilledButton(
        onPressed: () => context.pop((_text.text, _audience)),
        child: const Text('Share for 24 hours'),
      ),
    ],
  );
}
