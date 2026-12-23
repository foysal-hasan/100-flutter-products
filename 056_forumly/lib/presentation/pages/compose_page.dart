import 'package:forumly/core/core.dart';

import '../../domain/forum.dart';
import '../../domain/rules.dart';
import '../forum_scope.dart';
import '../widgets/community_badge.dart';
import 'drafts_page.dart';
import 'thread_page.dart';

/// Writes a new thread, continues a [draft], or edits a published thread.
class ComposePage extends StatefulWidget {
  const ComposePage({super.key, this.communityId, this.draft, this.editing});

  final String? communityId;
  final Draft? draft;
  final ForumThread? editing;

  @override
  State<ComposePage> createState() => _ComposePageState();
}

class _ComposePageState extends State<ComposePage> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(
    text: widget.editing?.title ?? widget.draft?.title,
  );
  late final _body = TextEditingController(
    text: widget.editing?.body ?? widget.draft?.body,
  );
  late String? _communityId =
      widget.editing?.communityId ??
      widget.draft?.communityId ??
      widget.communityId;
  late Flair _flair =
      widget.editing?.flair ?? widget.draft?.flair ?? Flair.discussion;

  bool get _hasText =>
      _title.text.trim().isNotEmpty || _body.text.trim().isNotEmpty;

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  Future<void> _saveDraft() async {
    final cubit = context.read<CollectionCubit<Draft>>();
    final draft = Draft(
      id: widget.draft?.id ?? newId(),
      title: _title.text.trim(),
      body: _body.text.trim(),
      communityId: _communityId,
      flair: _flair,
      updatedAt: DateTime.now(),
    );
    context
      ..pop<void>()
      ..toast('Draft saved');
    await (widget.draft == null ? cubit.add(draft) : cubit.update(draft));
  }

  void _publish() {
    if (!_form.currentState!.validate()) return;
    if (_communityId == null) return context.toast('Choose a community first');
    final cubit = context.read<CollectionCubit<ForumThread>>();
    final now = DateTime.now();
    if (widget.editing case final current?) {
      cubit.update(
        current.copyWith(
          title: _title.text.trim(),
          body: _body.text.trim(),
          flair: _flair,
          editedAt: editMark(current.createdAt, now),
        ),
      );
      context
        ..pop<void>()
        ..toast('Thread updated');
      return;
    }
    final thread = ForumThread(
      id: newId(),
      communityId: _communityId!,
      flair: _flair,
      title: _title.text.trim(),
      body: _body.text.trim(),
      authorId: context.meId,
      createdAt: now,
      vote: 1,
    );
    cubit.add(thread);
    if (widget.draft case final draft?) {
      context.read<CollectionCubit<Draft>>().remove(draft.id);
    }
    context.toast('Thread published');
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => ThreadPage(threadId: thread.id)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final forum = context.watchForum();
    final drafts = context.watch<CollectionCubit<Draft>>().items.length;
    final isEditing = widget.editing != null;
    final similar = isEditing
        ? const <ForumThread>[]
        : similarThreads(_title.text, forum.visibleThreads);
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit thread' : 'New thread'),
        actions: [
          if (!isEditing && _hasText)
            TextButton(onPressed: _saveDraft, child: const Text('Save draft'))
          else if (!isEditing && drafts > 0 && widget.draft == null)
            TextButton(
              onPressed: () => context.push<void>(const DraftsPage()),
              child: Text('Drafts ($drafts)'),
            ),
          const SizedBox(width: Gap.sm),
        ],
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
          children: [
            _CommunityPicker(
              communities: forum.communities,
              selected: forum.community(_communityId),
              onSelected: isEditing
                  ? null
                  : (c) => setState(() => _communityId = c.id),
            ),
            const SizedBox(height: Gap.md),
            ChoiceChips<Flair>(
              values: Flair.values,
              selected: _flair,
              labelOf: (f) => f.label,
              onSelected: (f) => setState(() => _flair = f),
            ),
            const SizedBox(height: Gap.lg),
            TextFormField(
              controller: _title,
              maxLength: 120,
              textCapitalization: TextCapitalization.sentences,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: _flair == Flair.question
                    ? 'Ask one clear question'
                    : 'Title',
              ),
              validator: titleProblem,
            ),
            if (similar.isNotEmpty) _Similar(threads: similar),
            const SizedBox(height: Gap.sm),
            TextFormField(
              controller: _body,
              minLines: 7,
              maxLines: 14,
              maxLength: 2000,
              textCapitalization: TextCapitalization.sentences,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                hintText: 'Share the details. Use @handle to mention someone.',
                alignLabelWithHint: true,
              ),
              validator: Validators.required,
            ),
            const SizedBox(height: Gap.md),
            FilledButton(
              onPressed: _publish,
              child: Text(isEditing ? 'Save changes' : 'Publish'),
            ),
          ],
        ),
      ),
    );
  }
}

class _CommunityPicker extends StatelessWidget {
  const _CommunityPicker({
    required this.communities,
    required this.selected,
    required this.onSelected,
  });

  final List<Community> communities;
  final Community? selected;
  final ValueChanged<Community>? onSelected;

  Future<void> _pick(BuildContext context) async {
    final sorted = communities.toList()
      ..sort((a, b) => (b.joined ? 1 : 0).compareTo(a.joined ? 1 : 0));
    final picked = await context.sheet<Community>(
      (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Post to', style: context.text.titleLarge),
          const SizedBox(height: Gap.sm),
          for (final c in sorted)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CommunityBadge(c, size: 40),
              title: Text(c.name),
              subtitle: Text('${Fmt.compact(c.memberCount)} members'),
              trailing: c.joined ? const Pill('Joined') : null,
              onTap: () => context.pop(c),
            ),
        ],
      ),
    );
    if (picked != null) onSelected?.call(picked);
  }

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.all(12),
    onTap: onSelected == null ? null : () => _pick(context),
    child: Row(
      children: [
        if (selected case final c?)
          CommunityBadge(c, size: 36)
        else
          const Icon(Icons.tag_rounded, size: 36),
        const SizedBox(width: Gap.md),
        Expanded(
          child: Text(
            selected?.name ?? 'Choose a community',
            style: context.text.titleMedium,
          ),
        ),
        if (onSelected != null) const Icon(Icons.expand_more_rounded),
      ],
    ),
  );
}

class _Similar extends StatelessWidget {
  const _Similar({required this.threads});

  final List<ForumThread> threads;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: Gap.sm),
    padding: const EdgeInsets.fromLTRB(14, 12, 6, 6),
    decoration: BoxDecoration(
      color: context.colors.tertiary.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Already discussed?', style: context.text.titleSmall),
        for (final t in threads)
          InkWell(
            onTap: () => context.push<void>(ThreadPage(threadId: t.id)),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      t.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded, size: 20),
                ],
              ),
            ),
          ),
      ],
    ),
  );
}
