import 'package:currencygo/core/core.dart';

import '../domain/currency.dart';
import '../domain/payment.dart';
import '../domain/trip.dart';
import 'cubits/settings_cubit.dart';

/// Lookups shared by most pages. Methods starting with `watch` subscribe.
extension TravelContext on BuildContext {
  Currency? currency(String code) =>
      read<CollectionCubit<Currency>>().byId(code);

  List<Currency> watchCurrencies() => watch<CollectionCubit<Currency>>().items;

  /// Home currency, falling back to a plain dollar while loading.
  Currency watchHome() {
    final code = watch<SettingsCubit>().state.home;
    return watch<CollectionCubit<Currency>>().byId(code) ?? _dollar;
  }

  Currency get home => currency(read<SettingsCubit>().state.home) ?? _dollar;

  String paidWithLabel(String id) => id == cashId
      ? 'Cash on hand'
      : read<CollectionCubit<PaymentOption>>().byId(id)?.name ?? 'Removed card';
}

const _dollar = Currency(
  id: 'USD',
  name: 'US Dollar',
  symbol: r'$',
  history: [1],
);

extension HomeMoney on Currency {
  /// Formats a US dollar amount in this currency.
  String ofUsd(double usd) => format(usd * rate);
}
