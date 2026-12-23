import 'package:posly/core/core.dart';

import '../../domain/item.dart';
import '../cubits/preferences_cubit.dart';
import '../cubits/ticket_cubit.dart';
import 'keypad.dart';
import 'options_sheet.dart';
import 'ticket_parts.dart';

class ItemTile extends StatelessWidget {
  const ItemTile(this.item, {super.key});

  final Item item;

  void _add(BuildContext context) {
    if (item.groupIds.isNotEmpty) {
      context.sheet<void>((_) => OptionsSheet(item));
    } else if (!context.read<TicketCubit>().add(item)) {
      context.toast('Only ${item.stock} left');
    }
  }

  @override
  Widget build(BuildContext context) {
    final units = context.select((TicketCubit c) => c.state.unitsOf(item.id));
    final soldOut = item.isSoldOut;
    final color = soldOut
        ? context.colors.surfaceContainerHighest
        : itemColor(item.category);
    final onColor = soldOut ? context.colors.onSurfaceVariant : Colors.white;
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: soldOut ? null : () => _add(context),
        child: Stack(
          children: [
            Positioned(
              right: -10,
              bottom: -12,
              child: Icon(
                itemIcon(item.category),
                size: 66,
                color: onColor.withValues(alpha: 0.14),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(right: units > 0 ? 22 : 0),
                      child: Text(
                        item.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.titleMedium?.copyWith(
                          color: onColor,
                          height: 1.15,
                        ),
                      ),
                    ),
                  ),
                  if (soldOut)
                    Text(
                      'Sold out',
                      style: context.text.labelMedium?.copyWith(color: onColor),
                    )
                  else ...[
                    if (item.isLow)
                      Text(
                        '${item.stock} left',
                        style: context.text.labelMedium?.copyWith(
                          color: const Color(0xFFFDE68A),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    Text(
                      context.money(item.priceCents),
                      style: context.text.titleSmall?.copyWith(color: onColor),
                    ),
                  ],
                ],
              ),
            ),
            if (units > 0)
              Positioned(
                right: 6,
                top: 6,
                child: CircleAvatar(
                  radius: 12,
                  backgroundColor: Colors.white,
                  child: Text(
                    '$units',
                    style: context.text.labelLarge?.copyWith(color: color),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Sells something that is not on the menu.
class CustomAmountTile extends StatelessWidget {
  const CustomAmountTile({super.key});

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.transparent,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
      side: BorderSide(color: context.colors.outlineVariant, width: 1.5),
    ),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: () => context.sheet<void>((_) => const _CustomAmountSheet()),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 6,
        children: [
          Icon(Icons.dialpad_rounded, color: context.colors.primary),
          Text('Custom', style: context.text.titleSmall),
        ],
      ),
    ),
  );
}

class _CustomAmountSheet extends StatefulWidget {
  const _CustomAmountSheet();

  @override
  State<_CustomAmountSheet> createState() => _CustomAmountSheetState();
}

class _CustomAmountSheetState extends State<_CustomAmountSheet> {
  final _name = TextEditingController();
  var _cents = 0;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        context.money(_cents),
        textAlign: TextAlign.center,
        style: context.text.displaySmall,
      ),
      const SizedBox(height: 14),
      TextField(
        controller: _name,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(hintText: 'What is it? (optional)'),
      ),
      const SizedBox(height: 14),
      Keypad(cents: _cents, onChanged: (c) => setState(() => _cents = c)),
      const SizedBox(height: 14),
      FilledButton(
        onPressed: _cents == 0
            ? null
            : () {
                context.read<TicketCubit>().addCustom(_name.text, _cents);
                context.pop<void>();
              },
        child: const Text('Add to ticket'),
      ),
    ],
  );
}
