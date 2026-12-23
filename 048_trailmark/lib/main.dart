import 'package:trailmark/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'trailmark',
    seed: mockSeed,
  );
  runApp(TrailMarkApp(services: services));
}
