import 'package:forumly/core/core.dart';

import '../../domain/forum.dart';
import '../../domain/rules.dart';
import '../forum_scope.dart';

const _palette = [
  Color(0xFF7C3AED), Color(0xFF2563EB), Color(0xFF0E7490), //
  Color(0xFF0F8A6B), Color(0xFFB45309), Color(0xFFDC2626), Color(0xFFDB2777),
];

/// Starts a community, or changes one the user moderates.
class EditCommunityPage extends StatefulWidget {
  const EditCommunityPage({super.key, this.editing});

  final Community? editing;

  @override
  State<EditCommunityPage> createState() => _EditCommunityPageState();
}

class _EditCommunityPageState extends State<EditCommunityPage> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.editing?.name);
  late final _about = TextEditingController(text: widget.editing?.about);
  late final _rules = [
    for (final rule in widget.editing?.rules ?? const ['Be kind'])
      TextEditingController(text: rule),
  ];
  late CommunityIcon _icon = widget.editing?.icon ?? CommunityIcon.books;
  late Color _color = widget.editing?.color ?? _palette.first;

  @override
  void dispose() {
    _name.dispose();
    _about.dispose();
    for (final rule in _rules) {
      rule.dispose();
    }
    super.dispose();
  }

  void _removeRule(int index) {
    final removed = _rules[index];
    setState(() => _rules.removeAt(index));
    WidgetsBinding.instance.addPostFrameCallback((_) => removed.dispose());
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<CollectionCubit<Community>>();
    final rules = [
      for (final r in _rules)
        if (r.text.trim().isNotEmpty) r.text.trim(),
    ];
    final current = widget.editing;
    if (current != null) {
      cubit.update(
        current.copyWith(
          name: _name.text.trim(),
          about: _about.text.trim(),
          icon: _icon,
          color: _color,
          rules: rules,
        ),
      );
    } else {
      cubit.add(
        Community(
          id: newId(),
          name: _name.text.trim(),
          about: _about.text.trim(),
          icon: _icon,
          color: _color,
          rules: rules,
          moderatorIds: [context.meId],
          createdAt: DateTime.now(),
          joined: true,
        ),
      );
    }
    context
      ..pop<void>()
      ..toast(current == null ? 'Your community is live' : 'Changes saved');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(
        widget.editing == null ? 'Start a community' : 'Edit community',
      ),
    ),
    body: Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                color: _color,
                borderRadius: BorderRadius.circular(26),
              ),
              child: Icon(_icon.icon, size: 44, color: Colors.white),
            ),
          ),
          const SizedBox(height: Gap.lg),
          _Swatches(
            selected: _color,
            onSelected: (c) => setState(() => _color = c),
          ),
          const SizedBox(height: Gap.md),
          Wrap(
            alignment: WrapAlignment.center,
            children: [
              for (final icon in CommunityIcon.values)
                IconButton(
                  tooltip: '${icon.name} icon',
                  isSelected: icon == _icon,
                  onPressed: () => setState(() => _icon = icon),
                  icon: Icon(
                    icon.icon,
                    color: icon == _icon
                        ? _color
                        : context.colors.onSurfaceVariant,
                  ),
                ),
            ],
          ),
          const SizedBox(height: Gap.lg),
          TextFormField(
            controller: _name,
            maxLength: 24,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Name'),
            validator: (v) => communityNameProblem(
              v,
              context.read<CollectionCubit<Community>>().items,
              editingId: widget.editing?.id,
            ),
          ),
          const SizedBox(height: Gap.sm),
          TextFormField(
            controller: _about,
            maxLength: 120,
            minLines: 2,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'What is it about?',
              alignLabelWithHint: true,
            ),
            validator: Validators.required,
          ),
          const SectionHeader(
            'Rules',
            padding: EdgeInsets.only(top: 8, bottom: 12),
          ),
          for (final (i, rule) in _rules.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: TextFormField(
                controller: rule,
                decoration: InputDecoration(
                  labelText: 'Rule ${i + 1}',
                  suffixIcon: IconButton(
                    tooltip: 'Remove rule',
                    onPressed: () => _removeRule(i),
                    icon: const Icon(Icons.close_rounded, size: 18),
                  ),
                ),
              ),
            ),
          if (_rules.length < 6)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () =>
                    setState(() => _rules.add(TextEditingController())),
                icon: const Icon(Icons.add_rounded),
                label: const Text('Add a rule'),
              ),
            ),
          const SizedBox(height: Gap.lg),
          FilledButton(
            onPressed: _save,
            child: Text(
              widget.editing == null ? 'Create community' : 'Save changes',
            ),
          ),
        ],
      ),
    ),
  );
}

class _Swatches extends StatelessWidget {
  const _Swatches({required this.selected, required this.onSelected});

  final Color selected;
  final ValueChanged<Color> onSelected;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    spacing: 10,
    children: [
      for (final (i, color) in _palette.indexed)
        Semantics(
          button: true,
          selected: color == selected,
          label: 'Colour ${i + 1}',
          child: GestureDetector(
            onTap: () => onSelected(color),
            child: Container(
              width: 34,
              height: 34,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  width: 2,
                  color: color == selected ? color : Colors.transparent,
                ),
              ),
              child: DecoratedBox(
                decoration: BoxDecoration(shape: BoxShape.circle, color: color),
              ),
            ),
          ),
        ),
    ],
  );
}
