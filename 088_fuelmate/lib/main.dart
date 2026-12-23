import 'package:fuelmate/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'fuelmate',
    seed: mockSeed,
  );
  runApp(FuelMateApp(services: services));
}
