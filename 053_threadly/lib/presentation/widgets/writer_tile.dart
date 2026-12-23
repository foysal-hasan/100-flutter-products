import 'package:threadly/core/core.dart';

import '../../domain/writer.dart';
import '../pages/writer_page.dart';
import 'lookups.dart';

class FollowButton extends StatelessWidget {
  const FollowButton(this.writer, {super.key});

  final Writer writer;

  @override
  Widget build(BuildContext context) {
    void toggle() => context.read<WritersCubit>().update(writer.toggleFollow());
    const size = Size(88, 38);
    const padding = EdgeInsets.symmetric(horizontal: 14);
    return writer.isFollowed
        ? OutlinedButton(
            style: OutlinedButton.styleFrom(
              minimumSize: size,
              padding: padding,
            ),
            onPressed: toggle,
            child: const Text('Following'),
          )
        : FilledButton(
            style: FilledButton.styleFrom(minimumSize: size, padding: padding),
            onPressed: toggle,
            child: Text(
              writer.followsMeSince == null ? 'Follow' : 'Follow back',
            ),
          );
  }
}

class WriterTile extends StatelessWidget {
  const WriterTile(this.writer, {super.key, this.trailing});

  final Writer writer;

  /// Defaults to a follow button.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: writer.id == me
        ? null
        : () => context.push<void>(WriterPage(id: writer.id)),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Avatar(context.nameOf(writer.id), size: 44),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.nameOf(writer.id),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleSmall,
                ),
                Text(
                  '@${writer.handle}',
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                if (writer.bio.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      writer.bio,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.bodyMedium,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          trailing ??
              (writer.id == me
                  ? const SizedBox.shrink()
                  : FollowButton(writer)),
        ],
      ),
    ),
  );
}
