import 'package:flutter/services.dart';
import 'package:salonly/core/core.dart';

import '../../domain/insights.dart';
import '../../domain/rewards.dart';
import '../salon.dart';
import '../widgets/petal_art.dart';
import 'gift_form_page.dart';

class GiftCardsPage extends StatefulWidget {
  const GiftCardsPage({super.key});

  @override
  State<GiftCardsPage> createState() => _GiftCardsPageState();
}

class _GiftCardsPageState extends State<GiftCardsPage> {
  final _code = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _claim(Salon salon) {
    final code = _code.text.trim().toUpperCase();
    final card = salon.giftCards.where((g) => g.id == code).firstOrNull;
    if (card == null || card.isMine) {
      setState(
        () => _error = card == null
            ? 'We do not know this code'
            : 'This card is already in your wallet',
      );
      return;
    }
    context.read<CollectionCubit<GiftCard>>().update(card.claimed());
    FocusScope.of(context).unfocus();
    setState(() {
      _error = null;
      _code.clear();
    });
    context.toast('${money(card.cents)} added to your wallet');
  }

  @override
  Widget build(BuildContext context) {
    final salon = Salon.watch(context);
    final myName = context.select((AccountCubit c) => c.state.user?.name ?? '');
    final mine = salon.giftCards.where((g) => g.isMine).toList();
    final sent = salon.giftCards
        .where((g) => !g.isMine && g.from == myName)
        .toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Gift cards')),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
          child: FilledButton(
            onPressed: () => context.push<void>(const GiftFormPage()),
            child: const Text('Send a gift card'),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          for (final g in mine)
            Padding(
              padding: const EdgeInsets.only(bottom: Gap.md),
              child: GiftCardView(g, balance: g.balance(salon.visits)),
            ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: Gap.md,
            children: [
              Expanded(
                child: TextField(
                  controller: _code,
                  textCapitalization: TextCapitalization.characters,
                  decoration: InputDecoration(
                    labelText: 'Add a code',
                    hintText: 'MINT-7305',
                    errorText: _error,
                  ),
                  onSubmitted: (_) => _claim(salon),
                ),
              ),
              OutlinedButton(
                onPressed: () => _claim(salon),
                child: const Text('Add'),
              ),
            ],
          ),
          if (sent.isNotEmpty) ...[
            const SectionHeader('Sent by you'),
            for (final g in sent)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('${money(g.cents)} for ${g.to}'),
                subtitle: Text('${g.id} · ${Fmt.date(g.boughtAt)}'),
                trailing: IconButton(
                  tooltip: 'Copy code',
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: g.id));
                    if (context.mounted) context.toast('Code copied');
                  },
                  icon: const Icon(Icons.copy_rounded, size: 20),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class GiftCardView extends StatelessWidget {
  const GiftCardView(this.card, {super.key, required this.balance});

  final GiftCard card;
  final int balance;

  @override
  Widget build(BuildContext context) {
    final white = context.text.bodyMedium?.copyWith(color: Colors.white);
    return AspectRatio(
      aspectRatio: 1.7,
      child: PetalArt(
        color: const Color(0xFFBE185D),
        seed: card.id.hashCode % 50,
        radius: 24,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    'Salonly',
                    style: context.text.titleLarge?.copyWith(
                      color: Colors.white,
                    ),
                  ),
                  const Spacer(),
                  Text(card.id, style: white),
                ],
              ),
              const Spacer(),
              Text(
                money(balance),
                style: context.text.displaySmall?.copyWith(color: Colors.white),
              ),
              if (balance != card.cents)
                Text('left of ${money(card.cents)}', style: white),
              const Spacer(),
              Text(
                card.message.isEmpty ? 'For ${card.to}' : card.message,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: white,
              ),
              Text('From ${card.from}', style: white),
            ],
          ),
        ),
      ),
    );
  }
}
