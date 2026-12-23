import 'package:brewhouse/core/core.dart';

import '../domain/clock.dart';
import '../domain/coffee_pass.dart';
import '../domain/drink_config.dart';
import '../domain/gift.dart';
import '../domain/menu_item.dart';
import '../domain/pickup_order.dart';
import '../domain/store.dart';
import '../domain/usual.dart';
import '../domain/wallet.dart';
import 'cubits/bag_cubit.dart';
import 'cubits/preferences_cubit.dart';
import 'formatting.dart';

/// Lookups and actions shared by several screens.
extension BrewhouseContext on BuildContext {
  /// The store picked for the next order.
  Store? watchStore() {
    final id = select((PreferencesCubit c) => c.state.storeId);
    final stores = watch<CollectionCubit<Store>>().items;
    return stores.where((s) => s.id == id).firstOrNull ?? stores.firstOrNull;
  }

  CoffeePass? watchPass() {
    final now = Clock.now();
    return watch<CollectionCubit<CoffeePass>>().items
        .where((p) => p.isActiveAt(now))
        .firstOrNull;
  }

  int watchBalance() =>
      Wallet.balance(watch<CollectionCubit<WalletEntry>>().items);

  void undoBar(String message, VoidCallback undo) => ScaffoldMessenger.of(this)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        action: SnackBarAction(label: 'Undo', onPressed: undo),
      ),
    );

  Future<bool> _record(
    WalletKind kind,
    int amount,
    String detail, {
    String? orderId,
  }) => read<CollectionCubit<WalletEntry>>().add(
    WalletEntry(
      id: newId(),
      kind: kind,
      amount: amount,
      at: Clock.now(),
      detail: detail,
      orderId: orderId,
    ),
  );

  void addUsual(Usual usual) {
    final item = read<CollectionCubit<MenuItem>>().byId(usual.itemId);
    if (item == null) {
      toast('${usual.name} is no longer on the menu');
      return;
    }
    read<BagCubit>().add(BagLine(item: item, config: usual.config));
    toast('${usual.name} is in your bag');
  }

  /// Puts everything that is still on the menu back in the bag.
  void orderAgain(PickupOrder order) {
    final menu = read<CollectionCubit<MenuItem>>();
    final bag = read<BagCubit>();
    final before = bag.state;
    var missing = 0;
    for (final line in order.lines) {
      final item = menu.byId(line.itemId);
      item == null
          ? missing++
          : bag.add(
              BagLine(item: item, config: line.config, quantity: line.quantity),
            );
    }
    undoBar(
      missing == 0
          ? 'Added to your bag'
          : 'Added, ${countLabel(missing, 'item')} no longer on the menu',
      () => bag.restore(before),
    );
  }

  /// Saves the order and charges the card. Returns false when either fails.
  Future<bool> placeOrder(PickupOrder order) async {
    final saved = await read<CollectionCubit<PickupOrder>>().add(order);
    if (!saved || !mounted) return saved;
    if (order.payment == PaymentMethod.wallet && order.total > 0) {
      await _record(
        WalletKind.purchase,
        -order.total,
        order.storeName,
        orderId: order.id,
      );
    }
    return true;
  }

  Future<void> cancelOrder(PickupOrder order) async {
    final now = Clock.now();
    if (!order.canCancelAt(now)) {
      toast('Too late, we are already brewing');
      return;
    }
    final saved = await read<CollectionCubit<PickupOrder>>().update(
      order.copyWith(cancelledAt: now),
    );
    if (!saved || !mounted) return;
    toast('Order ${order.code} cancelled');
    if (order.payment == PaymentMethod.wallet && order.total > 0) {
      await _record(
        WalletKind.refund,
        order.total,
        order.storeName,
        orderId: order.id,
      );
    }
  }

  Future<void> topUp(int amount) async {
    final bonus = Wallet.bonusFor(amount);
    toast(
      bonus == 0
          ? '${usd(amount)} added'
          : '${usd(amount)} added, plus ${usd(bonus)} from us',
    );
    await _record(WalletKind.topUp, amount, 'Visa ending 4242');
    if (bonus > 0 && mounted) {
      await _record(WalletKind.bonus, bonus, 'For adding ${usdWhole(amount)}');
    }
  }

  Future<void> buyPass(PassPlan plan) async {
    final passes = read<CollectionCubit<CoffeePass>>();
    final saved = await _record(WalletKind.pass, -plan.price, plan.title);
    if (!saved) return;
    // A renewal starts when the current pass ends.
    final now = Clock.now();
    final running = passes.items
        .where((p) => p.endsAt.isAfter(now))
        .map((p) => p.endsAt)
        .fold(now.dateOnly, (a, b) => a.isAfter(b) ? a : b);
    await passes.add(CoffeePass(id: newId(), plan: plan, startsAt: running));
  }

  Future<bool> sendGift(Gift gift) async {
    final saved = await read<CollectionCubit<Gift>>().add(gift);
    if (saved && mounted) {
      await _record(WalletKind.giftSent, -gift.amount, 'To ${gift.person}');
    }
    return saved;
  }

  Future<void> redeemGift(Gift gift) async {
    final gifts = read<CollectionCubit<Gift>>();
    final saved = await _record(
      WalletKind.giftReceived,
      gift.amount,
      'From ${gift.person}',
    );
    if (saved) await gifts.update(gift.redeem(Clock.now()));
  }
}
