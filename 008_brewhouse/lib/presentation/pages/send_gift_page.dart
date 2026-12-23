import 'package:brewhouse/core/core.dart';

import '../../domain/clock.dart';
import '../../domain/gift.dart';
import '../actions.dart';
import '../formatting.dart';

class SendGiftPage extends StatefulWidget {
  const SendGiftPage({super.key});

  @override
  State<SendGiftPage> createState() => _SendGiftPageState();
}

class _SendGiftPageState extends State<SendGiftPage> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _message = TextEditingController();
  int _amount = Gift.amounts.first;
  bool _sending = false;

  @override
  void dispose() {
    _name.dispose();
    _message.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (!_form.currentState!.validate()) return;
    final now = Clock.now();
    setState(() => _sending = true);
    final gift = Gift(
      id: newId(),
      code: Gift.codeFrom(now.microsecondsSinceEpoch),
      amount: _amount,
      person: _name.text.trim(),
      message: _message.text.trim(),
      createdAt: now,
      isIncoming: false,
    );
    final sent = await context.sendGift(gift);
    if (!mounted) return;
    setState(() => _sending = false);
    if (sent) {
      context
        ..pop<void>()
        ..toast('Gift ready. Share code ${gift.code}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final balance = context.watchBalance();
    final enough = balance >= _amount;
    return Scaffold(
      appBar: AppBar(title: const Text('Send a coffee')),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: FilledButton(
          onPressed: _sending || !enough ? null : _send,
          child: Text(
            enough
                ? 'Create gift for ${usd(_amount)}'
                : 'Your card holds ${usd(balance)}',
          ),
        ),
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
          children: [
            _Preview(
              amount: _amount,
              name: _name.text.trim(),
              message: _message.text.trim(),
            ),
            const SizedBox(height: Gap.xl),
            ChoiceChips<int>(
              values: Gift.amounts,
              selected: _amount,
              labelOf: usdWhole,
              onSelected: (v) => setState(() => _amount = v),
            ),
            const SizedBox(height: Gap.lg),
            TextFormField(
              controller: _name,
              validator: Validators.required,
              onChanged: (_) => setState(() {}),
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Who is it for?'),
            ),
            const SizedBox(height: Gap.lg),
            TextFormField(
              controller: _message,
              maxLength: 80,
              minLines: 2,
              maxLines: 3,
              onChanged: (_) => setState(() {}),
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Message',
                alignLabelWithHint: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Preview extends StatelessWidget {
  const _Preview({
    required this.amount,
    required this.name,
    required this.message,
  });

  final int amount;
  final String name;
  final String message;

  @override
  Widget build(BuildContext context) {
    final ink = context.colors.onTertiary;
    return AppCard(
      color: context.colors.tertiary,
      padding: const EdgeInsets.all(20),
      child: SizedBox(
        height: 128,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    name.isEmpty ? 'For someone nice' : 'For $name',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleLarge?.copyWith(color: ink),
                  ),
                ),
                Icon(Icons.coffee_rounded, color: ink),
              ],
            ),
            const SizedBox(height: 4),
            Expanded(
              child: Text(
                message.isEmpty ? 'A coffee, on me.' : message,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.text.bodyLarge?.copyWith(color: ink),
              ),
            ),
            Text(
              usdWhole(amount),
              style: context.text.displaySmall?.copyWith(color: ink),
            ),
          ],
        ),
      ),
    );
  }
}
