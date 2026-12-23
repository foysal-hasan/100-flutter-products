import 'package:salonly/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'salonly',
    seed: mockSeed,
  );
  runApp(SalonlyApp(services: services));
}
