import 'package:mindbranch/core/core.dart';

import '../../domain/mind_map.dart';
import '../cubits/prefs_cubit.dart';
import '../map_context.dart';
import '../pages/brainstorm_page.dart';
import '../pages/editor_page.dart';
import '../pages/import_page.dart';
import 'text_prompt.dart';

/// Offers the ways to start a map in [folderId].
Future<void> showCreateSheet(
  BuildContext context, {
  required String folderId,
}) async {
  final choice = await context.sheet<Future<void> Function(BuildContext)>(
    (context) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('New map', style: context.text.titleLarge),
        const SizedBox(height: 8),
        for (final (icon, title, body, action) in [
          (
            Icons.hub_rounded,
            'Blank map',
            'Start from one central idea',
            (BuildContext c) => _blank(c, folderId),
          ),
          (
            Icons.timer_outlined,
            'Brainstorm',
            'Collect ideas against the clock',
            (BuildContext c) =>
                c.push<void>(BrainstormPage(folderId: folderId)),
          ),
          (
            Icons.format_list_bulleted_rounded,
            'From an outline',
            'Paste an indented list',
            (BuildContext c) => c.push<void>(ImportPage(folderId: folderId)),
          ),
        ])
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: CircleAvatar(
              backgroundColor: context.colors.primary.withValues(alpha: 0.12),
              foregroundColor: context.colors.primary,
              child: Icon(icon),
            ),
            title: Text(title),
            subtitle: Text(body),
            onTap: () => context.pop(action),
          ),
      ],
    ),
  );
  if (choice != null && context.mounted) await choice(context);
}

Future<void> _blank(BuildContext context, String folderId) async {
  final title = await promptText(
    context,
    title: 'Central idea',
    action: 'Create map',
  );
  if (title == null || !context.mounted) return;
  final map = MindMap.withBranches(
    title,
    const [],
    layout: context.read<PrefsCubit>().state.layout,
  ).copyWith(folderId: folderId);
  context.mapsCubit.add(map);
  await context.push<void>(EditorPage(mapId: map.id));
}
