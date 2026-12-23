import 'package:snapgrid/core/core.dart';

import '../../domain/creator.dart';
import '../../domain/photo.dart';
import '../../domain/post.dart';
import '../cubits/posts_cubit.dart';
import '../cubits/snap_settings_cubit.dart';
import '../widgets/photo_view.dart';

/// Caption, place and audience of a new post, a [draft] or an existing [post].
class PostFormPage extends StatefulWidget {
  const PostFormPage({
    super.key,
    this.photos = const [],
    this.draft,
    this.post,
  });

  final List<Photo> photos;
  final Post? draft;

  /// Published post being edited.
  final Post? post;

  @override
  State<PostFormPage> createState() => _PostFormPageState();
}

class _PostFormPageState extends State<PostFormPage> {
  late final Post? _source = widget.post ?? widget.draft;
  late final _caption = TextEditingController(text: _source?.caption);
  late final _place = TextEditingController(text: _source?.place);
  late final _altText = TextEditingController(text: _source?.altText);
  late var _audience =
      _source?.audience ?? context.read<SnapSettingsCubit>().state.audience;
  late var _commentsOff = _source?.commentsOff ?? false;

  bool get _isEdit => widget.post != null;

  @override
  void dispose() {
    _caption.dispose();
    _place.dispose();
    _altText.dispose();
    super.dispose();
  }

  Post _build() {
    final now = DateTime.now();
    final base =
        _source ??
        Post(id: newId(), authorId: me, photos: widget.photos, postedAt: now);
    return base.copyWith(
      photos: _isEdit ? null : widget.photos,
      postedAt: _isEdit ? null : now,
      editedAt: _isEdit ? now : null,
      caption: _caption.text.trim(),
      place: _place.text.trim(),
      altText: _altText.text.trim(),
      audience: _audience,
      commentsOff: _commentsOff,
    );
  }

  void _publish() {
    final posts = context.read<PostsCubit>();
    if (_isEdit) {
      posts.update(_build());
      context.pop();
      return;
    }
    posts.add(_build());
    if (widget.draft case final draft?) {
      context.read<DraftsCubit>().remove(draft.id);
    }
    _close('Post shared');
  }

  void _saveDraft() {
    final drafts = context.read<DraftsCubit>();
    widget.draft == null ? drafts.add(_build()) : drafts.update(_build());
    _close('Draft saved');
  }

  void _close(String message) {
    context.toast(message);
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final photos = widget.post?.photos ?? widget.photos;
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit post' : 'Details'),
        actions: [
          if (!_isEdit)
            TextButton(onPressed: _saveDraft, child: const Text('Save draft')),
          const SizedBox(width: 8),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: FilledButton(
            onPressed: _publish,
            child: Text(_isEdit ? 'Save changes' : 'Share'),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          SizedBox(
            height: 128,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: photos.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, i) => ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: SizedBox(
                  width: 104,
                  child: PhotoView(photos[i], label: 'Photo ${i + 1}'),
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          TextField(
            controller: _caption,
            minLines: 3,
            maxLines: 6,
            maxLength: Post.maxCaption,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Caption',
              hintText: 'Add #tags to be found',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _place,
            maxLength: 40,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Place',
              counterText: '',
              prefixIcon: Icon(Icons.place_outlined),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _altText,
            maxLength: 120,
            decoration: const InputDecoration(
              labelText: 'Description for screen readers',
              counterText: '',
            ),
          ),
          const SectionHeader('Who can see it'),
          AudiencePicker(
            value: _audience,
            onChanged: (a) => setState(() => _audience = a),
          ),
          const SizedBox(height: 8),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Turn off comments'),
            value: _commentsOff,
            onChanged: (off) => setState(() => _commentsOff = off),
          ),
        ],
      ),
    );
  }
}

class AudiencePicker extends StatelessWidget {
  const AudiencePicker({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final Audience value;
  final ValueChanged<Audience> onChanged;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: SegmentedButton<Audience>(
      segments: [
        for (final audience in Audience.values)
          ButtonSegment(
            value: audience,
            label: Text(audience.label),
            icon: Icon(
              audience == Audience.everyone
                  ? Icons.public_rounded
                  : Icons.stars_rounded,
            ),
          ),
      ],
      showSelectedIcon: false,
      selected: {value},
      onSelectionChanged: (s) => onChanged(s.first),
    ),
  );
}
