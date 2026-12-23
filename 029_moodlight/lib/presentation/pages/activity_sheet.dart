import 'package:moodlight/core/core.dart';

import '../../domain/activity.dart';
import '../../domain/mood_entry.dart';
import '../widgets/fields.dart';
import '../widgets/layout.dart';
import '../widgets/mood_context.dart';

/// Adds or edits an activity.
class ActivitySheet extends StatefulWidget {
  const ActivitySheet({super.key, this.activity});

  final Activity? activity;

  @override
  State<ActivitySheet> createState() => _ActivitySheetState();
}

class _ActivitySheetState extends State<ActivitySheet> {
  final _form = GlobalKey<FormState>();
  late final Activity? _old = widget.activity;
  late final _name = TextEditingController(text: _old?.name);
  late String _icon = _old?.icon ?? activityIcons.keys.first;
  late ActivityGroup _group = _old?.group ?? ActivityGroup.people;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  String? _validate(String? value) {
    final error = Validators.required(value);
    if (error != null) return error;
    final name = value!.trim().toLowerCase();
    final isTaken = context.read<CollectionCubit<Activity>>().items.any(
      (a) => a.id != _old?.id && a.name.toLowerCase() == name,
    );
    return isTaken ? 'You already have this activity' : null;
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final activity = Activity(
      id: _old?.id ?? newId(),
      name: _name.text.trim(),
      icon: _icon,
      group: _group,
      isArchived: _old?.isArchived ?? false,
    );
    final cubit = context.read<CollectionCubit<Activity>>();
    context.pop<void>();
    await (_old == null ? cubit.add(activity) : cubit.update(activity));
  }

  /// Used activities are archived so old entries keep their history.
  void _remove(Activity activity) {
    final isUsed = context.read<CollectionCubit<MoodEntry>>().items.any(
      (e) => e.activities.contains(activity.id),
    );
    if (isUsed) {
      final cubit = context.read<CollectionCubit<Activity>>()
        ..update(activity.withArchived(isArchived: !activity.isArchived));
      context.toastWithUndo(
        activity.isArchived ? 'Back in your list' : 'Hidden from new check-ins',
        () => cubit.update(activity),
      );
      context.pop<void>();
    } else {
      context
        ..removeWithUndo<Activity>(activity, '${activity.name} deleted')
        ..pop<void>();
    }
  }

  @override
  Widget build(BuildContext context) {
    final old = _old;
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            old == null ? 'New activity' : 'Edit activity',
            style: context.text.headlineSmall,
          ),
          const SizedBox(height: 18),
          TextFormField(
            controller: _name,
            maxLength: 16,
            validator: _validate,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(labelText: 'Name'),
          ),
          const FieldLabel('Group', top: 6),
          WrapChoice<ActivityGroup>(
            values: ActivityGroup.values,
            selected: _group,
            labelOf: (g) => g.label,
            onSelected: (g) => setState(() => _group = g),
          ),
          const FieldLabel('Icon'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final MapEntry(:key, :value) in activityIcons.entries)
                IconButton(
                  tooltip: key,
                  style: IconButton.styleFrom(
                    backgroundColor: key == _icon
                        ? context.colors.tertiary
                        : context.colors.surfaceContainerLow,
                    foregroundColor: key == _icon
                        ? context.colors.onTertiary
                        : null,
                  ),
                  onPressed: () => setState(() => _icon = key),
                  icon: Icon(value),
                ),
            ],
          ),
          const SizedBox(height: 22),
          FilledButton(onPressed: _save, child: const Text('Save activity')),
          if (old != null)
            TextButton(
              onPressed: () => _remove(old),
              child: Text(old.isArchived ? 'Use again' : 'Remove from list'),
            ),
        ],
      ),
    );
  }
}
