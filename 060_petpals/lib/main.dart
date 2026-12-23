import 'package:petpals/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'petpals',
    seed: mockSeed,
  );
  runApp(PetPalsApp(services: services));
}
