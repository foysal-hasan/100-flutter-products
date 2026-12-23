import 'package:flutter/services.dart';
import 'package:unitly/core/core.dart';

import '../../domain/records.dart';
import '../../domain/units.dart';
import '../cubits/settings_cubit.dart';
import '../widgets/category_style.dart';
import '../widgets/measurement_form.dart';
import '../widgets/unit_field.dart';

class ProjectPage extends StatelessWidget {
  const ProjectPage({super.key, required this.id});

  final String id;

  void _update(BuildContext context, Project next) => context
      .read<CollectionCubit<Project>>()
      .update(next.copyWith(updatedAt: DateTime.now()));

  Future<void> _edit(
    BuildContext context,
    Project project,
    List<Unit> units, [
    Measurement? item,
  ]) async {
    final result = await context.sheet<Measurement>(
      (_) => MeasurementForm(units: units, item: item),
    );
    if (result == null || !context.mounted) return;
    _update(
      context,
      project.copyWith(
        items: item == null
            ? [...project.items, result]
            : [for (final i in project.items) i.id == item.id ? result : i],
      ),
    );
  }

  void _remove(BuildContext context, Project project, Measurement item) {
    final cubit = context.read<CollectionCubit<Project>>();
    _update(
      context,
      project.copyWith(
        items: project.items.where((i) => i.id != item.id).toList(),
      ),
    );
    context.showUndo('${item.name} removed', () => cubit.update(project));
  }

  Future<void> _changeTarget(
    BuildContext context,
    Project project,
    List<Unit> units,
    Unit target,
  ) async {
    final picked = await context.sheet<Unit>(
      (_) => UnitPicker(units: units, selected: target),
    );
    if (picked != null && context.mounted) {
      _update(context, project.copyWith(target: picked.symbol));
    }
  }

  Future<void> _copy(
    BuildContext context,
    Project project,
    Unit? Function(String) unitOf,
    Unit target,
  ) async {
    final text = [
      'Name,Quantity,Value,Unit,Total ${target.symbol}',
      for (final i in project.items)
        '"${i.name.replaceAll('"', '""')}",${i.quantity},'
            '${formatValue(i.value)},${i.unit},'
            '${formatValue(lineTotal(i, unitOf, target) ?? 0)}',
      'Total,,,,${formatValue(projectTotal(project, unitOf, target))}',
    ].join('\n');
    await Clipboard.setData(ClipboardData(text: text));
    if (context.mounted) context.toast('Project copied as CSV');
  }

  void _delete(BuildContext context, Project project) {
    final cubit = context.read<CollectionCubit<Project>>()..remove(project.id);
    context
      ..showUndo('${project.name} deleted', () => cubit.add(project))
      ..pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final project = context.watch<CollectionCubit<Project>>().byId(id);
    if (project == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.checklist_rounded,
          title: 'Project removed',
        ),
      );
    }
    final catalog = context.watchCatalog();
    final settings = context.watch<SettingsCubit>().state;
    final units = settings.ordered(catalog.unitsOf(project.category));
    Unit? unitOf(String symbol) => catalog.find(project.category, symbol);
    final target = unitOf(project.target) ?? units.first;
    return Scaffold(
      appBar: AppBar(
        title: Text(project.name),
        actions: [
          IconButton(
            tooltip: 'Copy as CSV',
            onPressed: project.items.isEmpty
                ? null
                : () => _copy(context, project, unitOf, target),
            icon: const Icon(Icons.copy_rounded),
          ),
          IconButton(
            tooltip: 'Delete project',
            onPressed: () => _delete(context, project),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
          const SizedBox(width: 4),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _edit(context, project, units),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add measurement'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        children: [
          _TotalCard(
            total: projectTotal(project, unitOf, target),
            target: target,
            onChangeUnit: () => _changeTarget(context, project, units, target),
          ),
          const SizedBox(height: 14),
          if (project.items.isEmpty)
            const EmptyState(
              icon: Icons.straighten_rounded,
              title: 'Nothing measured yet',
              message: 'Add the first measurement in any unit you like.',
            )
          else
            Card(
              child: Column(
                children: [
                  for (final (i, item) in project.items.indexed) ...[
                    if (i > 0) const Divider(indent: 16),
                    ListTile(
                      contentPadding: const EdgeInsets.only(left: 16, right: 4),
                      title: Text(item.name),
                      subtitle: Text(
                        '${item.quantity > 1 ? '${item.quantity} × ' : ''}'
                        '${settings.format(item.value)} ${item.unit}',
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(switch (lineTotal(item, unitOf, target)) {
                            null => 'Unit missing',
                            final v => _short(settings, v),
                          }, style: context.text.titleMedium),
                          IconButton(
                            tooltip: 'Remove ${item.name}',
                            onPressed: () => _remove(context, project, item),
                            icon: const Icon(Icons.close_rounded, size: 20),
                          ),
                        ],
                      ),
                      onTap: () => _edit(context, project, units, item),
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }

  static String _short(UnitSettings settings, double v) =>
      settings.format(v.abs() < 1 ? v : double.parse(v.toStringAsFixed(2)));
}

class _TotalCard extends StatelessWidget {
  const _TotalCard({
    required this.total,
    required this.target,
    required this.onChangeUnit,
  });

  final double total;
  final Unit target;
  final VoidCallback onChangeUnit;

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsCubit>().state;
    final onPrimary = context.colors.onPrimary;
    return AppCard(
      color: context.colors.primary,
      padding: const EdgeInsets.all(18),
      onTap: onChangeUnit,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Total',
                  style: context.text.bodyLarge?.copyWith(color: onPrimary),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '${ProjectPage._short(settings, total)} ${target.symbol}',
                    style: context.text.displaySmall?.copyWith(
                      color: onPrimary,
                    ),
                  ),
                ),
                Text(
                  target.name,
                  style: context.text.bodyMedium?.copyWith(color: onPrimary),
                ),
              ],
            ),
          ),
          Icon(
            Icons.unfold_more_rounded,
            color: onPrimary,
            semanticLabel: 'Change unit',
          ),
        ],
      ),
    );
  }
}
