import 'package:calendo/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'calendo',
    seed: mockSeed,
  );
  runApp(CalendoApp(services: services));
}
