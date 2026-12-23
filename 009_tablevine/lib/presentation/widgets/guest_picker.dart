import 'package:tablevine/core/core.dart';

import '../../domain/guest.dart';
import '../formatting.dart';
import '../pages/guest_form_page.dart';

/// Pops with the ids of the chosen guests.
class GuestPicker extends StatefulWidget {
  const GuestPicker({super.key, required this.selected, required this.max});

  final Set<String> selected;
  final int max;

  @override
  State<GuestPicker> createState() => _GuestPickerState();
}

class _GuestPickerState extends State<GuestPicker> {
  late final Set<String> _picked = {...widget.selected};

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('Who is coming?', style: context.text.headlineSmall),
      Text(
        'Up to ${countLabel(widget.max, 'guest')} besides you',
        style: context.text.bodyMedium?.copyWith(
          color: context.colors.onSurfaceVariant,
        ),
      ),
      const SizedBox(height: Gap.sm),
      for (final g in context.watch<CollectionCubit<Guest>>().items)
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          secondary: Avatar(g.name, size: 40),
          title: Text(g.name),
          subtitle: g.needs.isEmpty ? null : Text(g.needs.join(', ')),
          value: _picked.contains(g.id),
          onChanged: !_picked.contains(g.id) && _picked.length >= widget.max
              ? null
              : (on) => setState(
                  () => on! ? _picked.add(g.id) : _picked.remove(g.id),
                ),
        ),
      TextButton.icon(
        onPressed: () => context.push<void>(const GuestFormPage()),
        icon: const Icon(Icons.person_add_alt_rounded),
        label: const Text('New guest'),
      ),
      const SizedBox(height: Gap.md),
      SizedBox(
        width: double.infinity,
        child: FilledButton(
          onPressed: () => context.pop(_picked),
          child: const Text('Done'),
        ),
      ),
    ],
  );
}

/// Avatars with names. Shows a hint when nobody is chosen.
class GuestStrip extends StatelessWidget {
  const GuestStrip({super.key, required this.guests});

  final List<Guest> guests;

  @override
  Widget build(BuildContext context) => guests.isEmpty
      ? Text(
          'Add names and we pass on allergies and diets for you.',
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        )
      : Wrap(
          spacing: Gap.lg,
          runSpacing: Gap.md,
          children: [
            for (final g in guests)
              Column(
                spacing: 5,
                children: [
                  Avatar(g.name, size: 48),
                  Text(
                    g.name.split(' ').first,
                    style: context.text.labelMedium,
                  ),
                ],
              ),
          ],
        );
}

/// Dietary needs of the whole table.
class NeedsBanner extends StatelessWidget {
  const NeedsBanner({super.key, required this.needs});

  final Map<String, int> needs;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: context.colors.tertiary.withValues(alpha: 0.18),
      borderRadius: BorderRadius.circular(6),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        Text('The kitchen will know', style: context.text.titleSmall),
        Text(
          needs.entries
              .map((e) => e.value == 1 ? e.key : '${e.value} x ${e.key}')
              .join(', '),
          style: context.text.bodyMedium,
        ),
      ],
    ),
  );
}
