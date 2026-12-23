import 'package:artfolio/core/core.dart';

import '../../domain/prints.dart';
import '../cubits/gallery_prefs.dart';

class GallerySettingsPage extends StatelessWidget {
  const GallerySettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<GalleryPrefsCubit>();
    final prefs = cubit.state;
    return SettingsPage(
      appName: 'Artfolio',
      privacy: const [
        'Published works, comments and shows are visible to everyone. Drafts '
            'and collections are visible to you only.',
        'Images are drawn on your device from a recipe. No picture is uploaded.',
        'Your delivery address is used for print orders and nothing else.',
      ],
      sections: [
        SettingsSection(
          title: 'Profile',
          children: [
            ListTile(
              title: const Text('Bio'),
              subtitle: Text(
                prefs.bio.isEmpty ? 'Tell people what you make' : prefs.bio,
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.sheet<void>((_) => const _BioSheet()),
            ),
          ],
        ),
        SettingsSection(
          title: 'Gallery',
          children: [
            ListTile(
              title: const Text('Columns'),
              trailing: SegmentedButton<int>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: 1, label: Text('1')),
                  ButtonSegment(value: 2, label: Text('2')),
                  ButtonSegment(value: 3, label: Text('3')),
                ],
                selected: {prefs.columns},
                onSelectionChanged: (v) =>
                    cubit.save(prefs.copyWith(columns: v.first)),
              ),
            ),
            SwitchListTile(
              title: const Text('Show titles and artists'),
              value: prefs.showLabels,
              onChanged: (v) => cubit.save(prefs.copyWith(showLabels: v)),
            ),
            SwitchListTile(
              title: const Text('Start new works as drafts'),
              value: prefs.saveAsDraft,
              onChanged: (v) => cubit.save(prefs.copyWith(saveAsDraft: v)),
            ),
          ],
        ),
        SettingsSection(
          title: 'Prints',
          children: [
            ListTile(
              title: const Text('Preferred frame'),
              trailing: DropdownButton<PrintFrame>(
                value: prefs.frame,
                underline: const SizedBox.shrink(),
                items: [
                  for (final frame in PrintFrame.values)
                    DropdownMenuItem(value: frame, child: Text(frame.label)),
                ],
                onChanged: (v) => cubit.save(prefs.copyWith(frame: v)),
              ),
            ),
            SwitchListTile(
              title: const Text('Sizes in inches'),
              value: prefs.useInches,
              onChanged: (v) => cubit.save(prefs.copyWith(useInches: v)),
            ),
          ],
        ),
      ],
    );
  }
}

class _BioSheet extends StatefulWidget {
  const _BioSheet();

  @override
  State<_BioSheet> createState() => _BioSheetState();
}

class _BioSheetState extends State<_BioSheet> {
  late final _bio = TextEditingController(
    text: context.read<GalleryPrefsCubit>().state.bio,
  );

  @override
  void dispose() {
    _bio.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 14,
    children: [
      Text('Your bio', style: context.text.titleLarge),
      TextField(
        controller: _bio,
        maxLength: 120,
        maxLines: 3,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(
          hintText: 'One or two short sentences',
        ),
      ),
      FilledButton(
        onPressed: () {
          final prefs = context.read<GalleryPrefsCubit>();
          prefs.save(prefs.state.copyWith(bio: _bio.text.trim()));
          context.pop<void>();
        },
        child: const Text('Save bio'),
      ),
    ],
  );
}
