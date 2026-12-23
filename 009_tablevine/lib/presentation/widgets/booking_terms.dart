import 'package:tablevine/core/core.dart';

import '../formatting.dart';

/// Plain-language cancellation policy.
class BookingTerms extends StatelessWidget {
  const BookingTerms({
    super.key,
    required this.party,
    required this.at,
    required this.depositPerGuest,
    required this.freeCancelHours,
  });

  final int party;
  final DateTime at;
  final int depositPerGuest;
  final int freeCancelHours;

  @override
  Widget build(BuildContext context) {
    final deadline = at.subtract(Duration(hours: freeCancelHours));
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: Gap.md,
      children: [
        Icon(
          Icons.info_outline_rounded,
          size: 20,
          color: context.colors.onSurfaceVariant,
        ),
        Expanded(
          child: Text(
            depositPerGuest == 0
                ? 'Free to cancel until you sit down.'
                : 'Free to cancel until ${dateTimeLabel(deadline)}. After '
                      'that ${usd(depositPerGuest)} per guest is charged, '
                      '${usd(depositPerGuest * party)} in total.',
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}
