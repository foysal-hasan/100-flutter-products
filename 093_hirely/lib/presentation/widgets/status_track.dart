import 'package:hirely/core/core.dart';

import '../../domain/application.dart';
import 'job_card.dart';

class StatusTrack extends StatelessWidget {
  const StatusTrack(this.status, {super.key});

  final ApplicationStatus status;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 6,
    children: [
      for (final step in ApplicationStatus.track)
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 6,
            children: [
              Container(
                height: 6,
                decoration: BoxDecoration(
                  color: step.index <= status.index
                      ? status.color
                      : context.colors.outlineVariant,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              Text(
                step.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.labelSmall?.copyWith(
                  fontWeight: step == status ? FontWeight.w800 : null,
                  color: step == status
                      ? null
                      : context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
    ],
  );
}
