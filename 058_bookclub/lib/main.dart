import 'package:bookclub/core/core.dart';

import 'app.dart';
import 'data/mock_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(
    namespace: 'bookclub',
    seed: mockSeed,
  );
  runApp(BookClubApp(services: services));
}
