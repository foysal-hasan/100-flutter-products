import 'package:snapgrid/core/core.dart';

import '../../domain/photo.dart';
import 'photo_view.dart';

/// Photo of the demo library with its place in the post.
class LibraryTile extends StatelessWidget {
  const LibraryTile({
    super.key,
    required this.photo,
    required this.position,
    required this.onTap,
  });

  final Photo photo;

  /// Index in the post, or -1.
  final int position;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Stack(
        fit: StackFit.expand,
        children: [
          PhotoView(photo, label: '${photo.scene.label}, ${photo.light.name}'),
          if (position >= 0)
            Align(
              alignment: Alignment.topRight,
              child: Container(
                width: 24,
                height: 24,
                margin: const EdgeInsets.all(5),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: context.colors.primary,
                ),
                child: Text(
                  '${position + 1}',
                  style: context.text.labelMedium?.copyWith(
                    color: context.colors.onPrimary,
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}
