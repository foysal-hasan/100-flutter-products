import 'package:scanvault/core/core.dart';

import '../../data/demo_camera.dart';
import '../../domain/document.dart';
import 'desk_view.dart';
import 'paper_view.dart';

/// A sheet on the desk turning into a clean page.
class ScanArt extends StatelessWidget {
  const ScanArt({super.key, this.height = 300});

  final double height;

  static final _sheet = deskSheets(DateTime(2026, 3, 12)).first;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    child: FittedBox(
      child: SizedBox(
        width: 330,
        height: 320,
        child: Stack(
          children: [
            Positioned(
              left: 6,
              top: 4,
              width: 210,
              height: 280,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: DeskView(
                  sheet: _sheet,
                  kind: DocumentKind.receipt,
                  outline: _sheet.quad,
                ),
              ),
            ),
            Positioned(
              right: 8,
              bottom: 6,
              width: 162,
              height: 216,
              child: Transform.rotate(
                angle: 0.05,
                child: PaperView(
                  page: DocPage(lines: _sheet.lines),
                  kind: DocumentKind.receipt,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
