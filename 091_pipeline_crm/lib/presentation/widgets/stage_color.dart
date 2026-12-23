import 'package:pipeline_crm/core/core.dart';

import '../../domain/deal.dart';
import '../../domain/deal_health.dart';
import '../../domain/quote.dart';

extension StageColor on DealStage {
  Color get color => switch (this) {
    DealStage.lead => const Color(0xFF0284C7),
    DealStage.qualified => const Color(0xFF7C3AED),
    DealStage.proposal => const Color(0xFFD97706),
    DealStage.negotiation => const Color(0xFFDB2777),
    DealStage.won => const Color(0xFF059669),
    DealStage.lost => const Color(0xFF64748B),
  };
}

extension QuoteColor on QuoteStatus {
  Color get color => switch (this) {
    QuoteStatus.draft => const Color(0xFF64748B),
    QuoteStatus.pending => const Color(0xFFD97706),
    QuoteStatus.approved => const Color(0xFF7C3AED),
    QuoteStatus.sent => const Color(0xFF0284C7),
    QuoteStatus.accepted => const Color(0xFF059669),
    QuoteStatus.declined => const Color(0xFFDC2626),
  };
}

extension IssueStyle on HealthIssue {
  Color get color => switch (this) {
    HealthIssue.pastClose => const Color(0xFFDC2626),
    HealthIssue.idle => const Color(0xFFD97706),
    HealthIssue.noNextStep => const Color(0xFF64748B),
  };

  IconData get icon => switch (this) {
    HealthIssue.pastClose => Icons.event_busy_rounded,
    HealthIssue.idle => Icons.hourglass_bottom_rounded,
    HealthIssue.noNextStep => Icons.flag_outlined,
  };
}
