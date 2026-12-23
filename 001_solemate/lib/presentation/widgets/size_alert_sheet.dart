import 'package:solemate/core/core.dart';

import '../../domain/size_alert.dart';
import '../../domain/sneaker.dart';
import '../cubits/preferences_cubit.dart';

/// Starts or stops watching a sold-out size.
class SizeAlertSheet extends StatelessWidget {
  const SizeAlertSheet({super.key, required this.shoe, required this.size});

  final Sneaker shoe;
  final int size;

  Future<void> _toggle(BuildContext context, {required bool isWatched}) async {
    final alerts = context.read<CollectionCubit<SizeAlert>>();
    final isDone = isWatched
        ? await alerts.remove(SizeAlert.idFor(shoe.id, size))
        : await alerts.add(
            SizeAlert(
              sneakerId: shoe.id,
              size: size,
              createdAt: DateTime.now(),
            ),
          );
    if (!context.mounted || !isDone) return;
    context
      ..pop<void>()
      ..toast(isWatched ? 'Alert removed' : 'We will tell you when it is back');
  }

  @override
  Widget build(BuildContext context) {
    final isWatched =
        context.watch<CollectionCubit<SizeAlert>>().byId(
          SizeAlert.idFor(shoe.id, size),
        ) !=
        null;
    final restock = shoe.nextRestock(size, DateTime.now());
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '${context.sizes.format(size)} is sold out',
          style: context.text.titleLarge,
        ),
        const SizedBox(height: Gap.sm),
        Text(
          restock == null
              ? 'No delivery is planned yet. Set an alert and you will find a '
                    'message in your inbox if this size returns.'
              : '${restock.quantity} pairs are due on '
                    '${Fmt.weekday(restock.at)}. Set an alert to be told the '
                    'moment they arrive.',
          style: context.text.bodyLarge,
        ),
        const SizedBox(height: Gap.xl),
        if (isWatched)
          OutlinedButton(
            onPressed: () => _toggle(context, isWatched: true),
            child: const Text('Stop watching this size'),
          )
        else
          FilledButton(
            onPressed: () => _toggle(context, isWatched: false),
            child: const Text('Tell me when it is back'),
          ),
      ],
    );
  }
}
