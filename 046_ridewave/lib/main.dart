import 'package:ridewave/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'ridewave',
    seed: mockSeed,
  );
  runApp(RideWaveApp(services: services));
}
