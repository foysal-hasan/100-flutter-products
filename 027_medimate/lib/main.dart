import 'package:medimate/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'medimate',
    seed: mockSeed,
  );
  runApp(MediMateApp(services: services));
}
