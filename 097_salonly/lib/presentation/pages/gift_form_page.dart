import 'dart:math';

import 'package:salonly/core/core.dart';

import '../../domain/insights.dart';
import '../../domain/rewards.dart';
import 'gift_cards_page.dart';

class GiftFormPage extends StatefulWidget {
  const GiftFormPage({super.key});

  @override
  State<GiftFormPage> createState() => _GiftFormPageState();
}

class _GiftFormPageState extends State<GiftFormPage> {
  final _form = GlobalKey<FormState>();
  final _to = TextEditingController();
  final _message = TextEditingController();
  int _cents = 5000;

  /// Without letters and digits that are easy to confuse.
  static const _alphabet = 'ACDEFGHJKLMNPQRTUVWXY3479';
  final String _code = () {
    final random = Random.secure();
    String part(int n) => [
      for (var i = 0; i < n; i++) _alphabet[random.nextInt(_alphabet.length)],
    ].join();
    return '${part(4)}-${part(4)}';
  }();

  @override
  void initState() {
    super.initState();
    _to.addListener(() => setState(() {}));
    _message.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _to.dispose();
    _message.dispose();
    super.dispose();
  }

  GiftCard _card(String from) => GiftCard(
    id: _code,
    cents: _cents,
    to: _to.text.trim(),
    from: from,
    message: _message.text.trim(),
    boughtAt: DateTime.now(),
  );

  void _send(String from) {
    if (!_form.currentState!.validate()) return;
    context.read<CollectionCubit<GiftCard>>().add(_card(from));
    context
      ..pop<void>()
      ..toast('Card created. Share the code $_code.');
  }

  @override
  Widget build(BuildContext context) {
    final from = context.select((AccountCubit c) => c.state.user?.name ?? 'Me');
    return Scaffold(
      appBar: AppBar(title: const Text('Send a gift card')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          children: [
            GiftCardView(_card(from), balance: _cents),
            const SectionHeader('Amount'),
            ChoiceChips<int>(
              values: const [2500, 5000, 7500, 10000, 20000],
              selected: _cents,
              labelOf: money,
              onSelected: (c) => setState(() => _cents = c),
            ),
            const SizedBox(height: Gap.xl),
            TextFormField(
              controller: _to,
              validator: Validators.required,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'For'),
            ),
            const SizedBox(height: Gap.lg),
            TextFormField(
              controller: _message,
              maxLength: 60,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Message (optional)',
              ),
            ),
            const SizedBox(height: Gap.lg),
            FilledButton(
              onPressed: () => _send(from),
              child: Text('Create card for ${money(_cents)}'),
            ),
          ],
        ),
      ),
    );
  }
}
