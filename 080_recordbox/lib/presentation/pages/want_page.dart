import 'package:recordbox/core/core.dart';

import '../../domain/crate.dart';
import '../cubits/crate_actions.dart';
import '../widgets/cover_art.dart';
import 'record_form_page.dart';
import 'want_form_page.dart';

/// Terms of one want and the copies on the market, fitting ones first.
class WantPage extends StatelessWidget {
  const WantPage({super.key, required this.id});

  final String id;

  void _delete(BuildContext context, Want want) {
    final wants = context.read<CollectionCubit<Want>>()..remove(want.id);
    context
      ..undoable('Removed from wantlist', () => wants.add(want))
      ..pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final crate = context.watchCrate();
    final want = crate.want(id);
    if (want == null) return Scaffold(appBar: AppBar());
    final listings = crate.listingsFor(want);
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: 'Edit want',
            onPressed: () => context.push<void>(WantFormPage(want: want)),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Remove from wantlist',
            onPressed: () => _delete(context, want),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
          child: OutlinedButton(
            onPressed: () => context.push<void>(RecordFormPage(fromWant: want)),
            child: const Text('I found it elsewhere'),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          Row(
            children: [
              SizedBox(
                width: 138,
                child: CoverArt(
                  title: want.title,
                  artist: want.artist,
                  color: want.color,
                  year: want.year,
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(want.title, style: context.text.headlineSmall),
                    Text(want.artist, style: context.text.titleMedium),
                    const SizedBox(height: 8),
                    Text(
                      '${want.genre}, ${want.year}',
                      style: context.text.bodyMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                    if (want.isPriority) ...[
                      const SizedBox(height: 8),
                      const Pill('Priority'),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          AppCard(
            child: Text(
              'Up to ${context.money(want.maxCents)} with shipping, disc graded '
              '${want.minimumMedia.label.toLowerCase()} or better.',
              style: context.text.titleMedium,
            ),
          ),
          if (want.notes.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 14),
              child: Text(want.notes, style: context.text.bodyLarge),
            ),
          SectionHeader(
            listings.isEmpty
                ? 'Copies for sale'
                : '${listings.length} for sale',
          ),
          if (listings.isEmpty)
            const Text('None right now. New copies show up in your inbox.'),
          for (final listing in listings)
            _ListingCard(want: want, listing: listing),
        ],
      ),
    );
  }
}

class _ListingCard extends StatelessWidget {
  const _ListingCard({required this.want, required this.listing});

  final Want want;
  final Listing listing;

  @override
  Widget build(BuildContext context) {
    final fits = listing.matches(want);
    final isGradeOk = listing.media.isAtLeast(want.minimumMedia);
    final over = listing.totalCents - want.maxCents;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(listing.seller, style: context.text.titleMedium),
                      Text(
                        '${listing.media.code} disc, ${listing.sleeve.code} '
                        'sleeve, ${Fmt.ago(listing.listedAt)}',
                        style: context.text.bodySmall?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      context.money(listing.totalCents),
                      style: context.text.titleLarge,
                    ),
                    Text(
                      '${context.money(listing.shippingCents)} shipping incl.',
                      style: context.text.bodySmall,
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(
                  fits
                      ? Icons.check_circle_rounded
                      : Icons.remove_circle_outline_rounded,
                  size: 20,
                  color: fits
                      ? context.positive
                      : context.colors.onSurfaceVariant,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    fits
                        ? 'Fits your terms'
                        : [
                            if (over > 0) '${context.money(over)} over',
                            if (!isGradeOk) 'graded too low',
                          ].join(', '),
                    style: context.text.bodyMedium,
                  ),
                ),
                if (fits)
                  TextButton(
                    onPressed: () => context.push<void>(
                      RecordFormPage(fromWant: want, listing: listing),
                    ),
                    child: const Text('I bought this'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
