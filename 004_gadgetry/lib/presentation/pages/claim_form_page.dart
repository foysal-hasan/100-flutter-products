import 'package:gadgetry/core/core.dart';

import '../../domain/claim.dart';
import '../../domain/device.dart';
import '../widgets/store_widgets.dart';
import 'claim_page.dart';

/// Reports a fault and shows the cost before anything is sent.
class ClaimFormPage extends StatefulWidget {
  const ClaimFormPage({super.key, required this.device});

  final Device device;

  @override
  State<ClaimFormPage> createState() => _ClaimFormPageState();
}

class _ClaimFormPageState extends State<ClaimFormPage> {
  final _form = GlobalKey<FormState>();
  final _description = TextEditingController();
  Issue? _issue;
  Handover _handover = Handover.courier;

  @override
  void dispose() {
    _description.dispose();
    super.dispose();
  }

  Future<void> _file(Issue issue) async {
    if (!_form.currentState!.validate()) return;
    final now = DateTime.now();
    final claims = context.read<CollectionCubit<Claim>>();
    final claim = Claim(
      id: 'RP-${now.millisecondsSinceEpoch % 10000}',
      deviceId: widget.device.id,
      deviceName: widget.device.name,
      issue: issue,
      description: _description.text.trim(),
      handover: _handover,
      cost: coverageFor(widget.device, issue, now).cost,
      filedAt: now,
    );
    if (!await claims.add(claim) || !mounted) return;
    await Navigator.of(context).pushReplacement<void, void>(
      MaterialPageRoute(builder: (_) => ClaimPage(claimId: claim.id)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final issue = _issue;
    final coverage = issue == null
        ? null
        : coverageFor(widget.device, issue, DateTime.now());
    return Scaffold(
      appBar: AppBar(title: Text('Repair ${widget.device.name}')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          children: [
            const SectionHeader('What is wrong?'),
            Wrap(
              spacing: Gap.sm,
              runSpacing: Gap.sm,
              children: [
                for (final option in Issue.values)
                  ChoiceChip(
                    label: Text(
                      option.label,
                      style: TextStyle(
                        color: option == issue
                            ? context.colors.onPrimary
                            : context.colors.onSurface,
                      ),
                    ),
                    selected: option == issue,
                    onSelected: (_) => setState(() => _issue = option),
                  ),
              ],
            ),
            if (coverage != null) ...[
              const SizedBox(height: Gap.lg),
              AppCard(
                child: Row(
                  spacing: Gap.md,
                  children: [
                    Icon(
                      coverage.isFree
                          ? Icons.verified_user_outlined
                          : Icons.receipt_long_outlined,
                      color: coverage.isFree
                          ? goodColor(context)
                          : context.colors.primary,
                    ),
                    Expanded(
                      child: Text(
                        coverage.reason,
                        style: context.text.bodyLarge,
                      ),
                    ),
                    Text(
                      coverage.isFree
                          ? 'Free'
                          : Fmt.money(coverage.cost, decimals: 0),
                      style: context.text.titleLarge,
                    ),
                  ],
                ),
              ),
            ],
            const SectionHeader('Describe it'),
            TextFormField(
              controller: _description,
              minLines: 3,
              maxLines: 6,
              maxLength: 300,
              textCapitalization: TextCapitalization.sentences,
              validator: (value) => (value ?? '').trim().length < 10
                  ? 'A sentence helps our technicians'
                  : null,
              decoration: const InputDecoration(
                hintText: 'When did it start? What have you tried?',
              ),
            ),
            const SectionHeader('How do we get it?'),
            for (final option in Handover.values)
              ChoiceCard(
                title: option.label,
                detail: option.detail,
                isSelected: option == _handover,
                onTap: () => setState(() => _handover = option),
              ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: FilledButton(
          onPressed: issue == null ? null : () => _file(issue),
          child: Text(
            coverage == null
                ? 'Choose what is wrong'
                : coverage.isFree
                ? 'Request free repair'
                : 'Request repair, ${Fmt.money(coverage.cost, decimals: 0)}',
          ),
        ),
      ),
    );
  }
}
