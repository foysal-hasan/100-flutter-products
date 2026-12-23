import 'package:snapgrid/core/core.dart';

import '../../domain/photo.dart';
import 'photo_view.dart';

/// Swipeable photos with a position marker. Double-tap likes.
class PhotoCarousel extends StatefulWidget {
  const PhotoCarousel({
    super.key,
    required this.photos,
    required this.label,
    this.onTap,
    this.onLike,
    this.aspectRatio = 1,
  });

  final List<Photo> photos;
  final String label;
  final VoidCallback? onTap;
  final VoidCallback? onLike;
  final double aspectRatio;

  @override
  State<PhotoCarousel> createState() => _PhotoCarouselState();
}

class _PhotoCarouselState extends State<PhotoCarousel>
    with SingleTickerProviderStateMixin {
  late final _heart = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );
  int _index = 0;

  @override
  void dispose() {
    _heart.dispose();
    super.dispose();
  }

  void _like() {
    widget.onLike?.call();
    _heart.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: widget.aspectRatio,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(26),
      child: Stack(
        fit: StackFit.expand,
        children: [
          GestureDetector(
            onTap: widget.onTap,
            onDoubleTap: widget.onLike == null ? null : _like,
            child: PageView(
              onPageChanged: (i) => setState(() => _index = i),
              children: [
                for (final (i, photo) in widget.photos.indexed)
                  PhotoView(
                    photo,
                    label: widget.photos.length == 1
                        ? widget.label
                        : '${widget.label}, ${i + 1} of '
                              '${widget.photos.length}',
                  ),
              ],
            ),
          ),
          IgnorePointer(
            child: Center(
              child: AnimatedBuilder(
                animation: _heart,
                builder: (context, child) => Opacity(
                  opacity: _heart.isAnimating ? 1 - _heart.value : 0,
                  child: Transform.scale(
                    scale:
                        0.6 + Curves.easeOutBack.transform(_heart.value) * 0.6,
                    child: child,
                  ),
                ),
                child: const Icon(
                  Icons.favorite_rounded,
                  size: 96,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          if (widget.photos.length > 1)
            Positioned(
              right: 14,
              top: 14,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  '${_index + 1}/${widget.photos.length}',
                  style: context.text.labelMedium?.copyWith(
                    color: Colors.white,
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}
