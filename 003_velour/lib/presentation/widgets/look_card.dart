import 'package:velour/core/core.dart';

import '../../domain/look.dart';
import '../pages/look_page.dart';
import 'look_art.dart';

class LookCard extends StatelessWidget {
  const LookCard(this.look, {super.key, this.onTap});

  final Look look;

  /// Opens the look when null.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap ?? () => context.push<void>(LookPage(lookId: look.id)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: LookArt(look.pieces)),
        const SizedBox(height: 8),
        Text(
          look.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.text.titleSmall,
        ),
        Text(
          look.occasion.label,
          style: context.text.bodySmall?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ],
    ),
  );
}
