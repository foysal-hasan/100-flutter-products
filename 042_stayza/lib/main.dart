import 'package:stayza/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'stayza',
    seed: mockSeed,
  );
  runApp(StayzaApp(services: services));
}
