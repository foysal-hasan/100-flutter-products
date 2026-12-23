import 'package:keysafe/core/core.dart';

import '../../domain/health.dart';
import '../../domain/item.dart';
import '../../domain/password.dart';
import '../pages/item_page.dart';

const folderColors = [
  Color(0xFF0F766E),
  Color(0xFF4338CA),
  Color(0xFFB45309),
  Color(0xFF0369A1),
  Color(0xFFBE185D),
  Color(0xFF4D7C0F),
];

IconData kindIcon(ItemKind kind) => switch (kind) {
  ItemKind.login => Icons.key_rounded,
  ItemKind.card => Icons.credit_card_rounded,
  ItemKind.identity => Icons.badge_rounded,
  ItemKind.wifi => Icons.wifi_rounded,
  ItemKind.note => Icons.sticky_note_2_rounded,
};

Color kindColor(ItemKind kind) => switch (kind) {
  ItemKind.login => const Color(0xFF1E3A8A),
  ItemKind.card => const Color(0xFF0F766E),
  ItemKind.identity => const Color(0xFF7C3AED),
  ItemKind.wifi => const Color(0xFF0369A1),
  ItemKind.note => const Color(0xFFB45309),
};

IconData issueIcon(IssueKind kind) => switch (kind) {
  IssueKind.common => Icons.psychology_alt_rounded,
  IssueKind.weak => Icons.lock_open_rounded,
  IssueKind.reused => Icons.content_copy_rounded,
  IssueKind.old => Icons.history_rounded,
  IssueKind.insecure => Icons.no_encryption_rounded,
  IssueKind.expiring => Icons.event_busy_rounded,
};

Color strengthColor(Strength strength) => switch (strength) {
  Strength.weak => const Color(0xFFDC2626),
  Strength.fair => const Color(0xFFD97706),
  Strength.good => const Color(0xFF0891B2),
  Strength.strong => const Color(0xFF059669),
};

Color scoreColor(int score) => strengthColor(switch (score) {
  >= 90 => Strength.strong,
  >= 75 => Strength.good,
  >= 50 => Strength.fair,
  _ => Strength.weak,
});

/// [color] as a foreground: lightened in dark mode to stay readable.
Color toneOf(BuildContext context, Color color) {
  if (Theme.of(context).brightness == Brightness.light) return color;
  final hsl = HSLColor.fromColor(color);
  return hsl.lightness >= 0.65 ? color : hsl.withLightness(0.7).toColor();
}

extension UndoContext on BuildContext {
  /// Confirms a deletion and offers to take it back.
  void showUndo(String message, VoidCallback onUndo) =>
      ScaffoldMessenger.of(this)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(message),
            persist: false,
            action: SnackBarAction(label: 'Undo', onPressed: onUndo),
          ),
        );
}

/// Rounded tinted square holding an icon.
class IconBadge extends StatelessWidget {
  const IconBadge(this.icon, {super.key, this.color, this.size = 42});

  final IconData icon;
  final Color? color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final tone = toneOf(context, color ?? context.colors.primary);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: tone.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(size * 0.28),
      ),
      child: Icon(icon, color: tone, size: size * 0.5),
    );
  }
}

class DemoNotice extends StatelessWidget {
  const DemoNotice({super.key});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: const Color(0xFFD97706).withValues(alpha: 0.14),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      spacing: 10,
      children: [
        const Icon(Icons.warning_amber_rounded, color: Color(0xFFD97706)),
        Expanded(
          child: Text(
            'Demo only. Data is stored unencrypted. Do not enter real passwords.',
            style: context.text.bodySmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    ),
  );
}

class StrengthMeter extends StatelessWidget {
  const StrengthMeter(this.password, {super.key, this.bits});

  final String password;

  /// Known entropy, for example of a passphrase; estimated when null.
  final double? bits;

  @override
  Widget build(BuildContext context) {
    final entropy = bits ?? entropyBits(password);
    final strength = strengthOfBits(entropy);
    final color = strengthColor(strength);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Row(
          spacing: 6,
          children: [
            for (final step in Strength.values)
              Expanded(
                child: Container(
                  height: 6,
                  decoration: BoxDecoration(
                    color: password.isNotEmpty && step.index <= strength.index
                        ? color
                        : context.colors.outlineVariant,
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ),
          ],
        ),
        Text(
          password.isEmpty
              ? 'No password'
              : '${strength.label}, about ${entropy.round()} bits',
          style: context.text.labelMedium,
        ),
      ],
    );
  }
}

class ItemTile extends StatelessWidget {
  const ItemTile(this.item, {super.key, this.trailing});

  final VaultItem item;

  /// Replaces the strength dot.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final strength = strengthOf(item.password);
    return ListTile(
      onTap: () => context.push<void>(ItemPage(id: item.id)),
      leading: IconBadge(kindIcon(item.kind), color: kindColor(item.kind)),
      title: Row(
        children: [
          Flexible(
            child: Text(
              item.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (item.isFavourite)
            const Padding(
              padding: EdgeInsets.only(left: 6),
              child: Icon(
                Icons.star_rounded,
                size: 16,
                color: Color(0xFFF5A524),
                semanticLabel: 'Favourite',
              ),
            ),
        ],
      ),
      subtitle: Text(
        item.subtitle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing:
          trailing ??
          (item.password.isEmpty
              ? null
              : Tooltip(
                  message: '${strength.label} password',
                  child: Icon(
                    Icons.circle,
                    size: 12,
                    color: strengthColor(strength),
                  ),
                )),
    );
  }
}

/// Card listing [items] with dividers.
class ItemList extends StatelessWidget {
  const ItemList(this.items, {super.key, this.trailingOf});

  final List<VaultItem> items;
  final Widget Function(VaultItem item)? trailingOf;

  @override
  Widget build(BuildContext context) => Card(
    child: Column(
      children: [
        for (final (i, item) in items.indexed) ...[
          if (i > 0) const Divider(indent: 72),
          ItemTile(item, trailing: trailingOf?.call(item)),
        ],
      ],
    ),
  );
}
