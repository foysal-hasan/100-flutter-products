import 'package:meetcircle/core/core.dart';

import '../../domain/circle.dart';
import '../../domain/meetup.dart';
import '../../domain/member.dart';
import '../../domain/place.dart';
import '../widgets/lookups.dart';
import 'circle_page.dart';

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
  late final _question = TextEditingController(text: widget.circle?.question);
  late var _category = widget.circle?.category ?? Category.music;
  late var _area =
      widget.circle?.area ?? context.memberOf(me)?.area ?? Area.oldTown;
  late var _isPrivate = widget.circle?.isPrivate ?? false;

  @override
  void dispose() {
    _name.dispose();
    _about.dispose();
    _question.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<CirclesCubit>();
    final base =
        widget.circle ??
        Circle(
          id: newId(),
          name: '',
          about: '',
          category: _category,
          area: _area,
          organizerId: me,
          memberIds: const [me],
        );
    final waiting = _isPrivate
        ? const <String>[]
        : [for (final r in base.requests) r.memberId];
    final circle = base.copyWith(
      name: _name.text.trim(),
      about: _about.text.trim(),
      category: _category,
      area: _area,
      isPrivate: _isPrivate,
      question: _isPrivate ? _question.text.trim() : '',
      // Opening a circle lets everyone in who was waiting.
      memberIds: [...base.memberIds, ...waiting],
      requests: _isPrivate ? null : const [],
    );
    final navigator = Navigator.of(context)..pop();
    if (widget.circle == null) {
      cubit.add(circle);
      navigator.push(
        MaterialPageRoute<void>(builder: (_) => CirclePage(id: circle.id)),
      );
    } else {
      cubit.update(circle);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.circle == null ? 'New circle' : 'Edit circle'),
    ),
    bottomNavigationBar: SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: FilledButton(
          onPressed: _save,
          child: Text(widget.circle == null ? 'Create circle' : 'Save'),
        ),
      ),
    ),
    body: Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          TextFormField(
            controller: _name,
            maxLength: 30,
            validator: Validators.required,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Name'),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: _about,
            maxLength: 200,
            minLines: 2,
            maxLines: 5,
            validator: Validators.required,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'What brings you together?',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 12),
          ChoiceChips<Category>(
            values: Category.values,
            selected: _category,
            labelOf: (c) => c.label,
            onSelected: (c) => setState(() => _category = c),
          ),
          const SizedBox(height: 18),
          DropdownButtonFormField<Area>(
            initialValue: _area,
            decoration: const InputDecoration(labelText: 'Neighbourhood'),
            items: [
              for (final area in Area.values)
                DropdownMenuItem(value: area, child: Text(area.label)),
            ],
            onChanged: (v) => _area = v!,
          ),
          const SizedBox(height: 12),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Private circle'),
            subtitle: const Text(
              'You approve members, and only they see the events',
            ),
            value: _isPrivate,
            onChanged: (on) => setState(() => _isPrivate = on),
          ),
          if (_isPrivate) ...[
            const SizedBox(height: 8),
            TextFormField(
              controller: _question,
              maxLength: 80,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Question for new people (optional)',
              ),
            ),
          ],
        ],
      ),
    ),
  );
}
