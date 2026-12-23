import 'package:pantrypal/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'pantrypal',
    seed: mockSeed,
  );
  runApp(PantryPalApp(services: services));
}
