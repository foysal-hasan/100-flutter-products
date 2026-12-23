import 'package:currencygo/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'currencygo',
    seed: mockSeed,
  );
  runApp(CurrencyGoApp(services: services));
}
