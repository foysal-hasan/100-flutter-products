import 'package:comicverse/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'comicverse',
    seed: mockSeed,
  );
  runApp(ComicverseApp(services: services));
}
