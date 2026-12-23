import 'package:threadly/core/core.dart';

import '../../domain/library.dart';
import '../../domain/writer.dart';
import '../cubits/notes_cubit.dart';
import '../safety/undo_toast.dart';
import '../widgets/lookups.dart';
import '../widgets/writer_tile.dart';
import 'home_page.dart';

/// Groups of writers. Pinned ones become tabs on the home screen.
class CirclesPage extends StatelessWidget {
  const CirclesPage({super.key});

  void _togglePin(BuildContext context, Circle circle) {
    final cubit = context.read<CollectionCubit<Circle>>();
    final pinned = cubit.items.where((c) => c.isPinned).length;
    if (!circle.isPinned && pinned >= Circle.maxPinned) {
      context.toast('You can pin up to ${Circle.maxPinned} circles');
      return;
    }
    cubit.update(circle.copyWith(isPinned: !circle.isPinned));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Circles'),
      actions: [
        IconButton(
          tooltip: 'New circle',
          onPressed: () => context.push<void>(const CircleFormPage()),
          icon: const Icon(Icons.add_rounded),
        ),
        const SizedBox(width: 8),
      ],
    ),
    body: CollectionView<Circle>(
      empty: EmptyState(
        icon: Icons.workspaces_outline,
        title: 'No circles yet',
        message: 'Group writers to read them on their own tab.',
        actionLabel: 'New circle',
        onAction: () => context.push<void>(const CircleFormPage()),
      ),
      builder: (context, circles) => ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        itemCount: circles.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, i) {
          final circle = circles[i];
          return AppCard(
            onTap: () => context.push<void>(CirclePage(id: circle.id)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(circle.name, style: context.text.titleLarge),
                    ),
                    IconButton(
                      tooltip: circle.isPinned ? 'Unpin tab' : 'Pin as tab',
                      onPressed: () => _togglePin(context, circle),
                      icon: Icon(
                        circle.isPinned
                            ? Icons.push_pin_rounded
                            : Icons.push_pin_outlined,
                        color: circle.isPinned ? context.colors.tertiary : null,
                      ),
                    ),
                  ],
                ),
                if (circle.about.isNotEmpty)
                  Text(circle.about, style: context.text.bodyMedium),
                const SizedBox(height: 14),
                Row(
                  children: [
                    for (final id in circle.memberIds.take(6))
                      Align(
                        widthFactor: 0.78,
                        child: Avatar(context.nameOf(id), size: 34),
                      ),
                    const SizedBox(width: 16),
                    Text(
                      circle.memberIds.length == 1
                          ? '1 writer'
                          : '${circle.memberIds.length} writers',
                      style: context.text.bodyMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    ),
  );
}

/// Feed of one circle.
class CirclePage extends StatelessWidget {
  const CirclePage({super.key, required this.id});

  final String id;

  void _delete(BuildContext context, Circle circle) {
    final cubit = context.read<CollectionCubit<Circle>>();
    final messenger = ScaffoldMessenger.of(context);
    context.pop();
    cubit.remove(circle.id);
    showUndo(messenger, '${circle.name} deleted', () => cubit.add(circle));
  }

  @override
  Widget build(BuildContext context) {
    final circle = context.select((CollectionCubit<Circle> c) => c.byId(id));
    if (circle == null) return Scaffold(appBar: AppBar());
    final notes = context.watch<NotesCubit>().items;
    return Scaffold(
      appBar: AppBar(
        title: Text(circle.name),
        actions: [
          IconButton(
            tooltip: 'Edit circle',
            onPressed: () => context.push<void>(CircleFormPage(circle: circle)),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Delete circle',
            onPressed: () => _delete(context, circle),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: FeedList(
        context.watchRules().chronological(notes, circle.memberIds.toSet()),
        emptyTitle: 'No notes from this circle',
      ),
    );
  }
}

class CircleFormPage extends StatefulWidget {
  const CircleFormPage({super.key, this.circle});

  final Circle? circle;

  @override
  State<CircleFormPage> createState() => _CircleFormPageState();
}

class _CircleFormPageState extends State<CircleFormPage> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.circle?.name);
  late final _about = TextEditingController(text: widget.circle?.about);
  late var _circle = widget.circle ?? Circle(id: newId(), name: '');

  @override
  void dispose() {
    _name.dispose();
    _about.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    if (_circle.memberIds.isEmpty) {
      context.toast('Add at least one writer');
      return;
    }
    final cubit = context.read<CollectionCubit<Circle>>();
    final circle = _circle.copyWith(
      name: _name.text.trim(),
      about: _about.text.trim(),
    );
    widget.circle == null ? cubit.add(circle) : cubit.update(circle);
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final rules = context.watchRules();
    final writers = context
        .watch<WritersCubit>()
        .items
        .where((w) => w.id != me && !rules.isBlocked(w.id))
        .toList();
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.circle == null ? 'New circle' : 'Edit circle'),
        actions: [
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(64, 38)),
            onPressed: _save,
            child: const Text('Save'),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: Form(
        key: _form,
        child: ListView(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextFormField(
                    controller: _name,
                    maxLength: 20,
                    validator: Validators.required,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(labelText: 'Name'),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _about,
                    maxLength: 80,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'What is it about? (optional)',
                    ),
                  ),
                  SectionHeader(
                    'Writers (${_circle.memberIds.length})',
                    padding: const EdgeInsets.only(top: 12, bottom: 4),
                  ),
                ],
              ),
            ),
            for (final writer in writers)
              WriterTile(
                writer,
                trailing: Checkbox(
                  value: _circle.memberIds.contains(writer.id),
                  onChanged: (_) =>
                      setState(() => _circle = _circle.toggleMember(writer.id)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
