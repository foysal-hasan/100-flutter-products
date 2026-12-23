import 'package:podwave/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'podwave',
    seed: mockSeed,
  );
  runApp(PodwaveApp(services: services));
}
