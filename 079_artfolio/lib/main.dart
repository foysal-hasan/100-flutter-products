import 'package:artfolio/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'artfolio',
    seed: mockSeed,
  );
  runApp(ArtfolioApp(services: services));
}
