import 'package:snapgrid/core/core.dart';

import '../../domain/post.dart';
import '../cubits/snap_settings_cubit.dart';
import '../pages/post_page.dart';
import 'photo_view.dart';

/// Edge-to-edge grid of posts.
class PhotoGrid extends StatelessWidget {
  const PhotoGrid(this.posts, {super.key, this.showsPins = false});

  final List<Post> posts;
  final bool showsPins;

  @override
  Widget build(BuildContext context) => GridView.count(
    crossAxisCount: context.select(
      (SnapSettingsCubit c) => c.state.gridColumns,
    ),
    mainAxisSpacing: 4,
    crossAxisSpacing: 4,
    childAspectRatio: 0.8,
    padding: EdgeInsets.zero,
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    children: [
      for (final post in posts)
        Semantics(
          button: true,
          child: GestureDetector(
            onTap: () => context.push<void>(PostPage(id: post.id)),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  PhotoView(post.photos.first, label: post.description),
                  Positioned(
                    right: 8,
                    top: 8,
                    child: Icon(
                      showsPins && post.isPinned
                          ? Icons.push_pin_rounded
                          : post.photos.length > 1
                          ? Icons.filter_none_rounded
                          : null,
                      size: 17,
                      color: Colors.white,
                      shadows: const [Shadow(blurRadius: 6)],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
    ],
  );
}
