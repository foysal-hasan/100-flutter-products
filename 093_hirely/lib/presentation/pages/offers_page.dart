import 'package:hirely/core/core.dart';

import '../../domain/application.dart';
import '../cubits/career_desk.dart';
import '../cubits/preferences_cubit.dart';
import '../widgets/blocks.dart';
import '../widgets/job_card.dart';
import 'application_page.dart';

/// Offers side by side; the best value of each row is highlighted.
class OffersPage extends StatelessWidget {
  const OffersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final offers =
        context
            .watch<CollectionCubit<Application>>()
            .items
            .where(
              (a) => a.offer != null && a.status == ApplicationStatus.offer,
            )
            .toList()
          ..sort((a, b) => b.offer!.total.compareTo(a.offer!.total));
    final symbol = context.watch<PreferencesCubit>().state.currency.symbol;
    String money(num v) => Fmt.money(v, symbol: symbol, decimals: 0);
    return Scaffold(
      appBar: AppBar(title: const Text('Compare offers')),
      body: offers.isEmpty
          ? const EmptyState(
              icon: Icons.balance_rounded,
              title: 'No open offers',
              message: 'Add an offer to an application to compare it here.',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    spacing: 12,
                    children: [for (final a in offers) _OfferHeader(a)],
                  ),
                ),
                for (final (label, value, format, higherIsBetter)
                    in <
                      (String, num Function(Offer), String Function(num), bool)
                    >[
                      ('Total a year', (o) => o.total * 1000, money, true),
                      ('Base salary', (o) => o.base * 1000, money, true),
                      (
                        'Pay per working day',
                        (o) => o.perWorkingDay,
                        money,
                        true,
                      ),
                      ('Holidays', (o) => o.holidays, (v) => '$v days', true),
                      (
                        'Office days a week',
                        (o) => o.officeDays,
                        (v) => '$v',
                        false,
                      ),
                    ]) ...[
                  SectionHeader(label),
                  _CompareRow(
                    offers: offers,
                    value: value,
                    format: format,
                    higherIsBetter: higherIsBetter,
                  ),
                ],
                const SizedBox(height: 18),
                const Muted(
                  'Pay per working day divides the yearly total by 260 days minus holidays.',
                ),
              ],
            ),
    );
  }
}

class _OfferHeader extends StatelessWidget {
  const _OfferHeader(this.application);

  final Application application;

  @override
  Widget build(BuildContext context) {
    final job = context.job(application.jobId);
    return SizedBox(
      width: 168,
      child: AppCard(
        onTap: () =>
            context.push<void>(ApplicationPage(applicationId: application.id)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CompanyMark(job?.company ?? '?', size: 40),
            const SizedBox(height: 10),
            Text(
              job?.company ?? '',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.titleSmall,
            ),
            Muted('Reply by ${Fmt.dayMonth(application.offer!.replyBy)}'),
          ],
        ),
      ),
    );
  }
}

class _CompareRow extends StatelessWidget {
  const _CompareRow({
    required this.offers,
    required this.value,
    required this.format,
    required this.higherIsBetter,
  });

  final List<Application> offers;
  final num Function(Offer offer) value;
  final String Function(num value) format;
  final bool higherIsBetter;

  @override
  Widget build(BuildContext context) {
    final values = [for (final a in offers) value(a.offer!)];
    final sorted = [...values]..sort();
    final best = higherIsBetter ? sorted.last : sorted.first;
    final max = sorted.last;
    return AppCard(
      child: Column(
        spacing: 12,
        children: [
          for (final (i, a) in offers.indexed)
            ShareRow(
              label: context.job(a.jobId)?.company ?? '',
              value: format(values[i]),
              share: max == 0 ? 0 : values[i] / max,
              color: values[i] == best
                  ? const Color(0xFF059669)
                  : context.colors.onSurfaceVariant,
            ),
        ],
      ),
    );
  }
}
