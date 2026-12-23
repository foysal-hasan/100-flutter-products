import 'package:solemate/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'solemate',
    seed: mockSeed,
  );
  runApp(SolemateApp(services: services));
}
