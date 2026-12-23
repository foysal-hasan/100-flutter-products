import 'package:brewhouse/core/core.dart';
import 'package:flutter/services.dart';

import '../../domain/clock.dart';
import '../../domain/gift.dart';
import '../actions.dart';
import '../formatting.dart';
import 'send_gift_page.dart';

class GiftsPage extends StatefulWidget {
  const GiftsPage({super.key});

  @override
  State<GiftsPage> createState() => _GiftsPageState();
}

class _GiftsPageState extends State<GiftsPage> {
  final _code = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _redeem(Gift gift) {
    final problem = gift.redeemProblem(Clock.now());
    if (problem != null) {
      setState(() => _error = problem);
      return;
    }
    _code.clear();
    FocusScope.of(context).unfocus();
    context
      ..toast('${usd(gift.amount)} from ${gift.person} added')
      ..redeemGift(gift);
  }

  void _redeemCode() {
    final code = _code.text.trim().toUpperCase();
    final gift = context
        .read<CollectionCubit<Gift>>()
        .items
        .where((g) => g.code == code)
        .firstOrNull;
    gift == null
        ? setState(() => _error = 'We do not know this code')
        : _redeem(gift);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Gifts')),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: () => context.push<void>(const SendGiftPage()),
      icon: const Icon(Icons.redeem_rounded),
      label: const Text('Send a coffee'),
    ),
    body: CollectionView<Gift>(
      builder: (context, gifts) {
        final sorted = [...gifts]
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: Gap.sm,
              children: [
                Expanded(
                  child: TextField(
                    controller: _code,
                    onChanged: (_) => setState(() => _error = null),
                    textCapitalization: TextCapitalization.characters,
                    decoration: InputDecoration(
                      hintText: 'Gift code',
                      errorText: _error,
                    ),
                  ),
                ),
                FilledButton(
                  onPressed: _redeemCode,
                  child: const Text('Redeem'),
                ),
              ],
            ),
            for (final (title, incoming) in const [
              ('For you', true),
              ('Sent by you', false),
            ]) ...[
              SectionHeader(title),
              if (sorted.every((g) => g.isIncoming != incoming))
                Text(
                  incoming ? 'No gifts yet.' : 'Make someone\'s morning.',
                  style: context.text.bodyMedium,
                ),
              for (final gift in sorted.where((g) => g.isIncoming == incoming))
                Padding(
                  padding: const EdgeInsets.only(bottom: Gap.md),
                  child: _GiftCard(
                    gift: gift,
                    onRedeem: gift.redeemProblem(Clock.now()) == null
                        ? () => _redeem(gift)
                        : null,
                  ),
                ),
            ],
          ],
        );
      },
    ),
  );
}

class _GiftCard extends StatelessWidget {
  const _GiftCard({required this.gift, required this.onRedeem});

  final Gift gift;
  final VoidCallback? onRedeem;

  @override
  Widget build(BuildContext context) {
    final muted = context.text.bodySmall?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 6,
        children: [
          Row(
            spacing: Gap.md,
            children: [
              Avatar(gift.person, size: 42),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(gift.person, style: context.text.titleSmall),
                    Text(agoLabel(gift.createdAt), style: muted),
                  ],
                ),
              ),
              Text(usdWhole(gift.amount), style: context.text.headlineSmall),
            ],
          ),
          if (gift.message.isNotEmpty)
            Text(gift.message, style: context.text.bodyLarge),
          Row(
            children: [
              Expanded(
                child: Text(
                  gift.redeemedAt != null
                      ? 'Redeemed ${Fmt.dayMonth(gift.redeemedAt!)}'
                      : gift.code,
                  style: gift.redeemedAt != null
                      ? muted
                      : context.text.labelLarge?.copyWith(letterSpacing: 1),
                ),
              ),
              if (onRedeem != null)
                TextButton(
                  onPressed: onRedeem,
                  child: const Text('Add to card'),
                )
              else if (gift.redeemedAt == null)
                TextButton.icon(
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: gift.code)).ignore();
                    context.toast('Code copied');
                  },
                  icon: const Icon(Icons.copy_rounded, size: 18),
                  label: const Text('Copy code'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
