import 'package:focusdial/core/core.dart';

import '../../domain/focus.dart';
import '../widgets/visuals.dart';

class ProjectFormPage extends StatefulWidget {
  const ProjectFormPage({super.key, this.project});

  final Project? project;

  @override
  State<ProjectFormPage> createState() => _ProjectFormPageState();
}

class _ProjectFormPageState extends State<ProjectFormPage> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.project?.name);
  late int _color = widget.project?.color ?? ColorPicker.colors.first;
  late int _goal = widget.project?.weeklyGoal ?? 180;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<CollectionCubit<Project>>();
    final project = Project(
      id: widget.project?.id ?? newId(),
      name: _name.text.trim(),
      color: _color,
      weeklyGoal: _goal,
    );
    widget.project == null ? cubit.add(project) : cubit.update(project);
    context.pop<void>();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.project == null ? 'New project' : 'Edit project'),
    ),
    bottomNavigationBar: SafeArea(
      minimum: const EdgeInsets.all(Gap.lg),
      child: FilledButton(onPressed: _save, child: const Text('Save project')),
    ),
    body: Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          TextFormField(
            controller: _name,
            maxLength: 30,
            validator: Validators.required,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(labelText: 'Name'),
          ),
          const FieldLabel('Colour'),
          ColorPicker(
            value: _color,
            onChanged: (color) => setState(() => _color = color),
          ),
          const SizedBox(height: Gap.xl),
          Row(
            children: [
              Expanded(
                child: Text('Weekly goal', style: context.text.titleSmall),
              ),
              Text(
                _goal == 0 ? 'None' : formatMinutes(_goal),
                style: context.text.titleLarge,
              ),
            ],
          ),
          Slider(
            value: _goal.toDouble(),
            max: 1200,
            divisions: 20,
            activeColor: Color(_color),
            semanticFormatterCallback: (v) => formatMinutes(v.round()),
            onChanged: (v) => setState(() => _goal = v.round()),
          ),
          Text(
            _goal == 0
                ? 'Track time without a target.'
                : 'About ${formatMinutes((_goal / 5).round())} on each working day.',
            style: context.text.bodyMedium?.copyWith(color: context.muted),
          ),
        ],
      ),
    ),
  );
}
