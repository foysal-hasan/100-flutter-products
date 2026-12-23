import 'package:artfolio/core/core.dart';

import '../../domain/gallery.dart';
import '../cubits/gallery_actions.dart';
import '../widgets/art_canvas.dart';

/// Curates a show: words, wall colour, dates and a hanging order.
class ExhibitionFormPage extends StatefulWidget {
  const ExhibitionFormPage({super.key, this.exhibition});

  final Exhibition? exhibition;

  @override
  State<ExhibitionFormPage> createState() => _ExhibitionFormPageState();
}

class _ExhibitionFormPageState extends State<ExhibitionFormPage> {
  static const _walls = [
    0xFFF6EFE2,
    0xFFE4E7DC,
    0xFFD8C3B4,
    0xFF7A3E32,
    0xFF2F4B45,
    0xFF23313A,
  ];

  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.exhibition?.title);
  late final _statement = TextEditingController(
    text: widget.exhibition?.statement,
  );
  late int _wall = widget.exhibition?.wall ?? _walls.first;
  late List<String> _works = [...?widget.exhibition?.artworkIds];
  late DateTimeRange _dates = _initialDates();
  String? _problem;

  DateTimeRange _initialDates() {
    final show = widget.exhibition;
    final today = DateTime.now().dateOnly;
    return DateTimeRange(
      start: show?.opensAt ?? today,
      end: show?.closesAt ?? DateTime(today.year, today.month, today.day + 28),
    );
  }

  @override
  void dispose() {
    _title.dispose();
    _statement.dispose();
    super.dispose();
  }

  Future<void> _pickDates() async {
    final now = DateTime.now();
    final range = await showDateRangePicker(
      context: context,
      initialDateRange: _dates,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 1, now.month, now.day),
    );
    if (range != null && mounted) setState(() => _dates = range);
  }

  void _toggle(String id) => setState(() {
    _works = _works.contains(id)
        ? _works.where((w) => w != id).toList()
        : [..._works, id];
    _problem = null;
  });

  void _save() {
    final isValid = _form.currentState!.validate();
    final problem = exhibitionProblem(
      artworkIds: _works,
      opensAt: _dates.start,
      closesAt: _dates.end,
    );
    setState(() => _problem = problem);
    if (!isValid || problem != null) return;
    final cubit = context.read<CollectionCubit<Exhibition>>();
    final show = Exhibition(
      id: widget.exhibition?.id ?? newId(),
      title: _title.text.trim(),
      statement: _statement.text.trim(),
      curatorId: meId,
      wall: _wall,
      artworkIds: _works,
      opensAt: _dates.start,
      closesAt: _dates.end,
    );
    widget.exhibition == null ? cubit.add(show) : cubit.update(show);
    context
      ..pop<void>()
      ..toast('${show.title} is hung');
  }

  void _delete() {
    final cubit = context.read<CollectionCubit<Exhibition>>();
    final show = widget.exhibition!;
    cubit.remove(show.id);
    context.undoable('${show.title} taken down', () => cubit.add(show));
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final gallery = context.watchGallery();
    final hung = gallery.resolve(_works);
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.exhibition == null ? 'Curate a show' : 'Edit show'),
        actions: [
          if (widget.exhibition != null)
            IconButton(
              tooltip: 'Take down show',
              onPressed: _delete,
              icon: const Icon(Icons.delete_outline_rounded),
            ),
        ],
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            Container(
              height: 124,
              color: Color(_wall),
              alignment: Alignment.center,
              child: hung.isEmpty
                  ? Text(
                      'An empty wall',
                      style: context.text.titleMedium?.copyWith(
                        color: Color(_wall).computeLuminance() > 0.4
                            ? Colors.black87
                            : Colors.white,
                      ),
                    )
                  : ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.all(16),
                      itemCount: hung.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 12),
                      itemBuilder: (_, i) =>
                          SizedBox(width: 78, child: ArtCanvas(hung[i].recipe)),
                    ),
            ),
            const SizedBox(height: 12),
            Row(
              spacing: 10,
              children: [
                for (final (i, wall) in _walls.indexed)
                  Expanded(
                    child: Semantics(
                      button: true,
                      selected: _wall == wall,
                      label: 'Wall colour ${i + 1}',
                      child: InkWell(
                        onTap: () => setState(() => _wall = wall),
                        child: Container(
                          height: 40,
                          decoration: BoxDecoration(
                            color: Color(wall),
                            border: Border.all(
                              width: _wall == wall ? 3 : 1,
                              color: _wall == wall
                                  ? context.colors.tertiary
                                  : context.colors.outlineVariant,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            TextFormField(
              controller: _title,
              textCapitalization: TextCapitalization.words,
              validator: Validators.required,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _statement,
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
              validator: Validators.required,
              decoration: const InputDecoration(labelText: 'Wall text'),
            ),
            const SizedBox(height: 14),
            OutlinedButton.icon(
              onPressed: _pickDates,
              icon: const Icon(Icons.date_range_rounded),
              label: Text(
                '${Fmt.dayMonth(_dates.start)} to ${Fmt.date(_dates.end)}',
              ),
            ),
            SectionHeader(
              'Works, ${_works.length} of ${Exhibition.maximumWorks}',
            ),
            Text(
              'Tap in the order visitors should meet them.',
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            _WorkPicker(
              works: gallery.published,
              selected: _works,
              onTap: _toggle,
            ),
            if (_problem != null)
              Padding(
                padding: const EdgeInsets.only(top: 14),
                child: Text(
                  _problem!,
                  style: context.text.bodyLarge?.copyWith(
                    color: context.colors.error,
                  ),
                ),
              ),
            const SizedBox(height: 22),
            FilledButton(onPressed: _save, child: const Text('Hang the show')),
          ],
        ),
      ),
    );
  }
}

class _WorkPicker extends StatelessWidget {
  const _WorkPicker({
    required this.works,
    required this.selected,
    required this.onTap,
  });

  final List<Artwork> works;
  final List<String> selected;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) => GridView.builder(
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
      maxCrossAxisExtent: 100,
      childAspectRatio: 0.85,
      crossAxisSpacing: 8,
      mainAxisSpacing: 8,
    ),
    itemCount: works.length,
    itemBuilder: (context, i) {
      final position = selected.indexOf(works[i].id);
      return Semantics(
        button: true,
        selected: position >= 0,
        label: works[i].title,
        child: GestureDetector(
          key: ValueKey('pick_${works[i].id}'),
          onTap: () => onTap(works[i].id),
          child: Stack(
            fit: StackFit.expand,
            children: [
              ArtCanvas(works[i].recipe),
              if (position >= 0)
                Container(
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: const Color(0x66000000),
                    border: Border.all(
                      color: context.colors.tertiary,
                      width: 3,
                    ),
                  ),
                  child: Text(
                    '${position + 1}',
                    style: context.text.headlineSmall?.copyWith(
                      color: Colors.white,
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    },
  );
}
