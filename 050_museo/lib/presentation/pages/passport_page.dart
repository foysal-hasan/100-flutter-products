import 'package:museo/core/core.dart';

import '../../domain/museum.dart';
import '../../domain/tour.dart';
import '../guide_context.dart';
import '../widgets/painting.dart';
import 'artwork_page.dart';

/// Works seen per room. Unseen works are faded.
class PassportPage extends StatelessWidget {
  const PassportPage({super.key});

  @override
  Widget build(BuildContext context) {
    final works = context.watch<CollectionCubit<Artwork>>().items;
    final seen = context.watchSeen();
    final rooms = passport(works, seen);
    return Scaffold(
      appBar: AppBar(title: const Text('Passport')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        children: [
          Text(
            'A work is stamped when you hear its story to the end or mark it '
            'as seen.',
            style: context.text.bodyLarge?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          for (final MapEntry(:key, :value) in rooms.entries) ...[
            const SizedBox(height: Gap.xl),
            Row(
              children: [
                Expanded(
                  child: Text(
                    context.roomName(key),
                    style: context.text.titleLarge,
                  ),
                ),
                if (value.$1 == value.$2)
                  Pill(
                    'Complete',
                    icon: Icons.verified_rounded,
                    color: context.colors.tertiary,
                  )
                else
                  Text(
                    '${value.$1} of ${value.$2}',
                    style: context.text.titleSmall,
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              spacing: 8,
              children: [
                for (final w in works.where((w) => w.roomId == key))
                  Expanded(
                    child: _Stamp(work: w, seen: seen.contains(w.id)),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _Stamp extends StatelessWidget {
  const _Stamp({required this.work, required this.seen});

  final Artwork work;
  final bool seen;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: work.title,
    child: InkWell(
      onTap: () => context.push<void>(ArtworkPage(artworkId: work.id)),
      child: SizedBox(
        height: 92,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Opacity(opacity: seen ? 1 : 0.22, child: Painting(work)),
            if (seen)
              const Positioned(
                right: 4,
                bottom: 4,
                child: CircleAvatar(
                  radius: 11,
                  backgroundColor: Colors.white,
                  child: Icon(
                    Icons.verified_rounded,
                    size: 17,
                    color: Color(0xFF7C2D12),
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}
