import 'package:cinelog/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'cinelog',
    seed: mockSeed,
  );
  runApp(CinelogApp(services: services));
}
