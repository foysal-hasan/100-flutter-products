import 'package:packlight/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'packlight',
    seed: mockSeed,
  );
  runApp(PacklightApp(services: services));
}
