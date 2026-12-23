import 'package:unitly/core/core.dart';

import '../../domain/records.dart';
import '../../domain/units.dart';
import '../cubits/settings_cubit.dart';
import '../widgets/category_style.dart';
import 'project_page.dart';

/// Lists of measurements that add up in one unit.
class ProjectsPage extends StatelessWidget {
  const ProjectsPage({super.key});

  Future<void> _create(BuildContext context) async {
    final project = await context.sheet<Project>((_) => const _ProjectForm());
    if (project == null || !context.mounted) return;
    context.read<CollectionCubit<Project>>().add(project);
    context.push<void>(ProjectPage(id: project.id));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Projects')),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: () => _create(context),
      icon: const Icon(Icons.add_rounded),
      label: const Text('New project'),
    ),
    body: CollectionView<Project>(
      empty: EmptyState(
        icon: Icons.checklist_rounded,
        title: 'Measure once, add up anything',
        message:
            'Mix inches, metres and your own units. The total comes out in '
            'the unit you need.',
        actionLabel: 'New project',
        onAction: () => _create(context),
      ),
      builder: (context, all) {
        final projects = [...all]
          ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
          itemCount: projects.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (_, i) => _ProjectCard(projects[i]),
        );
      },
    ),
  );
}

class _ProjectCard extends StatelessWidget {
  const _ProjectCard(this.project);

  final Project project;

  @override
  Widget build(BuildContext context) {
    final catalog = context.watchCatalog();
    final settings = context.watch<SettingsCubit>().state;
    final target =
        catalog.find(project.category, project.target) ??
        project.category.units.first;
    final total = projectTotal(
      project,
      (s) => catalog.find(project.category, s),
      target,
    );
    return AppCard(
      onTap: () => context.push<void>(ProjectPage(id: project.id)),
      child: Row(
        children: [
          CategoryBadge(project.category, size: 44),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(project.name, style: context.text.titleMedium),
                Text(
                  '${project.items.length} items, '
                  '${Fmt.ago(project.updatedAt)}',
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            '${settings.format(_rounded(total))} ${target.symbol}',
            style: context.text.titleMedium?.copyWith(
              color: context.colors.primary,
            ),
          ),
        ],
      ),
    );
  }

  static double _rounded(double v) =>
      v.abs() < 1 ? v : double.parse(v.toStringAsFixed(2));
}

class _ProjectForm extends StatefulWidget {
  const _ProjectForm();

  @override
  State<_ProjectForm> createState() => _ProjectFormState();
}

class _ProjectFormState extends State<_ProjectForm> {
  static const _categories = [
    UnitCategory.length,
    UnitCategory.area,
    UnitCategory.mass,
    UnitCategory.volume,
    UnitCategory.time,
    UnitCategory.data,
    UnitCategory.energy,
    UnitCategory.count,
  ];

  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  UnitCategory _category = UnitCategory.length;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final settings = context.read<SettingsCubit>().state;
    context.pop(
      Project(
        id: newId(),
        name: _name.text.trim(),
        category: _category,
        target: settings.ordered(_category.units).first.symbol,
        items: const [],
        updatedAt: DateTime.now(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        Text('New project', style: context.text.titleLarge),
        TextFormField(
          controller: _name,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'Name',
            hintText: 'Garden fence',
          ),
          validator: Validators.required,
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final category in _categories)
              ChoiceChip(
                label: Text(
                  category.label,
                  style: TextStyle(
                    color: category == _category
                        ? context.colors.onPrimary
                        : context.colors.onSurface,
                  ),
                ),
                selected: category == _category,
                onSelected: (_) => setState(() => _category = category),
              ),
          ],
        ),
        FilledButton(onPressed: _save, child: const Text('Create project')),
      ],
    ),
  );
}
