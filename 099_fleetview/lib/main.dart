import 'package:fleetview/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'fleetview',
    seed: mockSeed,
  );
  runApp(FleetViewApp(services: services));
}
