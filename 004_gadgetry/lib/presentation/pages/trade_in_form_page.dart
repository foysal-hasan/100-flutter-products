import 'package:gadgetry/core/core.dart';

import '../../domain/trade_in.dart';
import '../widgets/device_art.dart';
import '../widgets/store_widgets.dart';

/// Model, condition and two checks lead to a live price.
class TradeInFormPage extends StatefulWidget {
  const TradeInFormPage({super.key});

  @override
  State<TradeInFormPage> createState() => _TradeInFormPageState();
}

class _TradeInFormPageState extends State<TradeInFormPage> {
  String? _modelId;
  DeviceCondition _condition = DeviceCondition.good;
  bool _powersOn = true;
  bool _hasCrack = false;

  double _value(TradeModel model) => tradeInValue(
    model,
    condition: _condition,
    powersOn: _powersOn,
    hasCrackedScreen: _hasCrack,
  );

  Future<void> _accept(TradeModel model) async {
    final now = DateTime.now();
    final isSaved = await context.read<CollectionCubit<TradeIn>>().add(
      TradeIn(
        id: newId(),
        modelId: model.id,
        name: model.name,
        kind: model.kind,
        condition: _condition,
        value: _value(model),
        createdAt: now,
      ),
    );
    if (!mounted || !isSaved) return;
    context
      ..pop<void>()
      ..toast('Offer saved, use it at checkout within 14 days');
  }

  @override
  Widget build(BuildContext context) {
    final models = context.watch<CollectionCubit<TradeModel>>();
    final model = models.byId(_modelId ?? '');
    return Scaffold(
      appBar: AppBar(title: const Text('Get an offer')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          const SectionHeader('Which device?'),
          SizedBox(
            height: 128,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: models.items.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, index) => _ModelTile(
                models.items[index],
                isSelected: models.items[index].id == _modelId,
                onTap: () => setState(() => _modelId = models.items[index].id),
              ),
            ),
          ),
          const SectionHeader('How does it look?'),
          for (final condition in DeviceCondition.values)
            ChoiceCard(
              title: condition.label,
              detail: condition.detail,
              isSelected: condition == _condition,
              onTap: () => setState(() => _condition = condition),
            ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('It turns on and charges'),
            value: _powersOn,
            onChanged: (value) => setState(() => _powersOn = value),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('The screen or lens is cracked'),
            value: _hasCrack,
            onChanged: (value) => setState(() => _hasCrack = value),
          ),
          const SizedBox(height: Gap.sm),
          Text(
            'Sign out of your accounts and erase the device before you send '
            'it. We check the condition on arrival.',
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Row(
          spacing: Gap.lg,
          children: [
            if (model != null)
              Text(
                Fmt.money(_value(model), decimals: 0),
                style: context.text.headlineMedium?.copyWith(
                  color: goodColor(context),
                ),
              ),
            Expanded(
              child: FilledButton(
                onPressed: model == null || _value(model) == 0
                    ? null
                    : () => _accept(model),
                child: Text(
                  model == null
                      ? 'Choose your device'
                      : _value(model) == 0
                      ? 'No value left, recycle it free'
                      : 'Save offer',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ModelTile extends StatelessWidget {
  const _ModelTile(this.model, {required this.isSelected, required this.onTap});

  final TradeModel model;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 108,
    child: Material(
      color: context.colors.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
          width: isSelected ? 2 : 1,
          color: isSelected
              ? context.colors.primary
              : context.colors.outlineVariant,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            spacing: 4,
            children: [
              Expanded(
                child: DeviceArt(
                  kind: model.kind,
                  color: isSelected
                      ? context.colors.primary
                      : const Color(0xFF6B7690),
                ),
              ),
              Text(
                model.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: context.text.labelMedium,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
