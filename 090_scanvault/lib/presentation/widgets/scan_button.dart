import 'package:scanvault/core/core.dart';

import '../pages/camera_page.dart';

class ScanButton extends StatelessWidget {
  const ScanButton({super.key, required this.heroTag, this.folderId});

  final String heroTag;

  /// Folder suggested for the new document.
  final String? folderId;

  @override
  Widget build(BuildContext context) => FloatingActionButton.extended(
    heroTag: heroTag,
    backgroundColor: context.colors.primary,
    foregroundColor: context.colors.onPrimary,
    onPressed: () => context.push<void>(CameraPage(folderId: folderId)),
    icon: const Icon(Icons.document_scanner_outlined),
    label: const Text('Scan'),
  );
}
