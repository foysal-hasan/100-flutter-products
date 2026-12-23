import 'package:scanvault/core/core.dart';

import '../../domain/document.dart';

/// Lifts dark tones so they stay readable on dark surfaces.
Color readable(BuildContext context, Color color) =>
    Theme.of(context).brightness == Brightness.dark
    ? Color.lerp(color, Colors.white, 0.42)!
    : color;

const warnColor = Color(0xFFB45309);

IconData kindIcon(DocumentKind kind) => switch (kind) {
  DocumentKind.receipt => Icons.receipt_long_outlined,
  DocumentKind.invoice => Icons.request_quote_outlined,
  DocumentKind.contract => Icons.handshake_outlined,
  DocumentKind.identity => Icons.badge_outlined,
  DocumentKind.letter => Icons.mail_outline_rounded,
  DocumentKind.note => Icons.edit_note_rounded,
};

/// `3 pages` or `1 page`.
String pagesLabel(int count) => '$count ${count == 1 ? 'page' : 'pages'}';

String expiryLabel(int days) => switch (days) {
  < -1 => 'Expired ${-days} days ago',
  -1 => 'Expired yesterday',
  0 => 'Last day today',
  1 => 'Expires tomorrow',
  <= 60 => 'Expires in $days days',
  _ => 'Expires in ${(days / 30.4).round()} months',
};

extension VaultContext on BuildContext {
  CollectionCubit<ScanDocument> get documents =>
      read<CollectionCubit<ScanDocument>>();

  void undoable(String message, VoidCallback onUndo) =>
      ScaffoldMessenger.of(this)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(message),
            persist: false,
            action: SnackBarAction(label: 'Undo', onPressed: onUndo),
          ),
        );

  /// Moves documents to the bin and offers to bring them back.
  void binWithUndo(List<ScanDocument> items) {
    final cubit = documents;
    final now = DateTime.now();
    for (final item in items) {
      cubit.update(item.copyWith(deletedAt: () => now));
    }
    undoable(
      items.length == 1
          ? '${items.single.title} moved to the bin'
          : '${items.length} documents moved to the bin',
      () {
        for (final item in items) {
          cubit.update(item);
        }
      },
    );
  }
}

/// Label on the left, value on the right.
class FactRow extends StatelessWidget {
  const FactRow(this.label, this.value, {super.key, this.color, this.onTap});

  final String label;
  final String value;
  final Color? color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: context.colors.onSurfaceVariant)),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: context.text.titleSmall?.copyWith(
                color: color ?? (onTap == null ? null : context.colors.primary),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
