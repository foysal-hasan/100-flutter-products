import 'package:helpdesk/core/core.dart';

import '../../domain/ticket.dart';

/// Stack of queue cards with SLA pills, used in onboarding and sign-in.
class QueueArt extends StatelessWidget {
  const QueueArt({super.key, this.count = 4});

  /// Number of cards to show.
  final int count;

  static const _cards = [
    ('Checkout fails with error 502', '0:42:10', Priority.urgent),
    ('Cannot reset my password', '3h 05m', Priority.high),
    ('Wrong VAT number', '6h 40m', Priority.normal),
    ('Add a second owner', '2d 4h', Priority.low),
  ];

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(20),
    child: ColoredBox(
      color: context.colors.primary.withValues(alpha: 0.12),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: SizedBox(
            width: 300,
            child: Column(
              spacing: 10,
              children: [
                for (final (i, (title, time, priority))
                    in _cards.take(count).indexed)
                  Transform.translate(
                    offset: Offset(i.isEven ? -8 : 8, 0),
                    child: _Ticket(title, time, priority),
                  ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _Ticket extends StatelessWidget {
  const _Ticket(this.title, this.time, this.priority);

  final String title;
  final String time;
  final Priority priority;

  @override
  Widget build(BuildContext context) => Material(
    elevation: 3,
    shadowColor: Colors.black26,
    color: context.colors.surfaceContainerLow,
    borderRadius: BorderRadius.circular(10),
    clipBehavior: Clip.antiAlias,
    child: Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        border: Border(left: BorderSide(color: priority.color, width: 5)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleSmall,
                ),
                Text(
                  priority.label,
                  style: context.text.labelSmall?.copyWith(
                    color: priority.color,
                  ),
                ),
              ],
            ),
          ),
          Pill(time, icon: Icons.timer_outlined, color: priority.color),
        ],
      ),
    ),
  );
}

/// A reply and an internal note, side by side.
class ReplyArt extends StatelessWidget {
  const ReplyArt({super.key});

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(20),
    child: ColoredBox(
      color: context.colors.primary.withValues(alpha: 0.12),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: SizedBox(
            width: 300,
            child: Column(
              spacing: 12,
              children: [
                _Line(
                  'Two payments went through, then it failed again.',
                  context.colors.surfaceContainerLow,
                  right: 40,
                ),
                const _Line(
                  'Provider confirms timeouts in one region.',
                  Color(0xFFFDE9C4),
                  left: 40,
                  icon: Icons.lock_outline_rounded,
                  dark: true,
                ),
                _Line(
                  'Hi Priya, it is fixed. All payments work again.',
                  context.colors.primary,
                  left: 40,
                  icon: Icons.bolt_rounded,
                  inverse: true,
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _Line extends StatelessWidget {
  const _Line(
    this.text,
    this.color, {
    this.left = 0,
    this.right = 0,
    this.icon,
    this.dark = false,
    this.inverse = false,
  });

  final String text;
  final Color color;
  final double left;
  final double right;
  final IconData? icon;
  final bool dark;
  final bool inverse;

  @override
  Widget build(BuildContext context) {
    final foreground = inverse
        ? context.colors.onPrimary
        : dark
        ? const Color(0xFF422006)
        : context.colors.onSurface;
    return Container(
      margin: EdgeInsets.only(left: left, right: right),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          if (icon != null) Icon(icon, size: 18, color: foreground),
          Expanded(
            child: Text(
              text,
              style: context.text.bodyMedium?.copyWith(color: foreground),
            ),
          ),
        ],
      ),
    );
  }
}
