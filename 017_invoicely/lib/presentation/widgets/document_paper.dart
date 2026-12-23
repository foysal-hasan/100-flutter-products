import 'package:invoicely/core/core.dart';

import '../../domain/document.dart';
import '../books.dart';

/// The printed page: letterhead, parties, lines, totals and an optional stamp.
class DocumentPaper extends StatelessWidget {
  const DocumentPaper({
    super.key,
    required this.kind,
    required this.code,
    required this.clientId,
    required this.totals,
    required this.dates,
    this.stamp,
    this.stampColor,
    this.note = '',
    this.footer,
    this.closing = const [],
  });

  final String kind;
  final String code;
  final String clientId;
  final Totals totals;

  /// Label and value pairs printed under the title.
  final List<(String, String)> dates;
  final String? stamp;
  final Color? stampColor;
  final String note;
  final String? footer;

  /// Extra amounts under the total, such as payments and balance.
  final List<(String, double)> closing;

  @override
  Widget build(BuildContext context) {
    final business = context.business;
    final client = context.watchClient(clientId);
    final muted = context.text.bodySmall?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    return CustomPaint(
      painter: _PaperPainter(
        context.colors.surfaceContainerLow,
        context.colors.outlineVariant,
        context.colors.primary,
      ),
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 26, 20, 34),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(business.name, style: context.text.titleMedium),
                          Text(
                            '${business.address}\n${business.taxId}',
                            style: muted,
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          kind,
                          style: context.text.titleLarge?.copyWith(
                            color: context.colors.primary,
                          ),
                        ),
                        Text(code, style: context.text.labelLarge),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 12,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('For', style: muted),
                          Text(
                            client?.company ?? 'Removed client',
                            style: context.text.titleSmall,
                          ),
                          if (client != null)
                            Text(
                              '${client.name}\n${client.address}',
                              style: context.text.bodySmall,
                            ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        for (final (label, value) in dates) ...[
                          Text(label, style: muted),
                          Text(value, style: context.text.titleSmall),
                          const SizedBox(height: 6),
                        ],
                      ],
                    ),
                  ],
                ),
                const Divider(height: 28),
                for (final item in totals.items) _LineRow(item: item),
                const Divider(height: 18),
                AmountRow('Subtotal', totals.subtotal),
                if (totals.discount > 0)
                  AmountRow(
                    'Discount ${_percent(totals.discountPercent)}',
                    -totals.discount,
                  ),
                if (totals.taxPercent > 0)
                  AmountRow('Tax ${_percent(totals.taxPercent)}', totals.tax),
                AmountRow('Total', totals.total, strong: true),
                for (final (label, value) in closing) AmountRow(label, value),
                if (note.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Text(note, style: context.text.bodyMedium),
                ],
                if (stamp != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(0, 18, 6, 6),
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: Transform.rotate(
                        angle: -0.12,
                        child: _Stamp(
                          stamp!,
                          stampColor ?? context.colors.tertiary,
                        ),
                      ),
                    ),
                  )
                else if (footer != null) ...[
                  const SizedBox(height: 14),
                  Text(footer!, style: muted),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _percent(double value) =>
      '${Fmt.number(value, decimals: value % 1 == 0 ? 0 : 1)}%';
}

class _LineRow extends StatelessWidget {
  const _LineRow({required this.item});

  final LineItem item;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(
      spacing: 12,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(item.description, style: context.text.titleSmall),
              Text(
                '${Fmt.number(item.quantity, decimals: item.quantity % 1 == 0 ? 0 : 2)} x ${context.money(item.rate)}'
                '${item.taxable ? '' : ', no tax'}',
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        Text(context.money(item.total)),
      ],
    ),
  );
}

class _Stamp extends StatelessWidget {
  const _Stamp(this.label, this.color);

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
    decoration: BoxDecoration(
      border: Border.all(color: color.withValues(alpha: 0.7), width: 2.5),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Text(
      label.toUpperCase(),
      style: context.text.titleMedium?.copyWith(
        color: color.withValues(alpha: 0.8),
        fontWeight: FontWeight.w800,
        letterSpacing: 2,
      ),
    ),
  );
}

class AmountRow extends StatelessWidget {
  const AmountRow(this.label, this.amount, {super.key, this.strong = false});

  final String label;
  final double amount;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final style = strong ? context.text.titleLarge : context.text.bodyMedium;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          Text(context.money(amount), style: style),
        ],
      ),
    );
  }
}

/// Paper with a coloured top edge and a torn bottom edge.
class _PaperPainter extends CustomPainter {
  const _PaperPainter(this.paper, this.border, this.accent);

  final Color paper;
  final Color border;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    const tooth = 7.0;
    final count = (size.width / (tooth * 2)).round();
    final step = size.width / count;
    final path = Path()
      ..moveTo(0, size.height - tooth)
      ..lineTo(0, 10)
      ..quadraticBezierTo(0, 0, 10, 0)
      ..lineTo(size.width - 10, 0)
      ..quadraticBezierTo(size.width, 0, size.width, 10)
      ..lineTo(size.width, size.height - tooth);
    for (var i = count - 1; i >= 0; i--) {
      path
        ..lineTo((i + 0.5) * step, size.height)
        ..lineTo(i * step, size.height - tooth);
    }
    path.close();
    canvas
      ..drawPath(path, Paint()..color = paper)
      ..save()
      ..clipPath(path)
      ..drawRect(Rect.fromLTWH(0, 0, size.width, 6), Paint()..color = accent)
      ..restore()
      ..drawPath(
        path,
        Paint()
          ..color = border
          ..style = PaintingStyle.stroke,
      );
  }

  @override
  bool shouldRepaint(_PaperPainter old) =>
      old.paper != paper || old.border != border || old.accent != accent;
}
