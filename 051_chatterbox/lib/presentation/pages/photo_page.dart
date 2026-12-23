import 'package:chatterbox/core/core.dart';

import '../../domain/message.dart';
import '../widgets/photo_art.dart';

/// Full-screen, zoomable photo.
class PhotoPage extends StatelessWidget {
  const PhotoPage({super.key, required this.attachment});

  final Attachment attachment;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.black,
    appBar: AppBar(
      backgroundColor: Colors.black,
      foregroundColor: Colors.white,
      title: Text(
        attachment.label.isEmpty ? 'Photo' : attachment.label,
        style: context.text.titleMedium?.copyWith(color: Colors.white),
      ),
    ),
    body: InteractiveViewer(
      maxScale: 4,
      child: Center(
        child: AspectRatio(
          aspectRatio: 3 / 4,
          child: PhotoArt(
            int.tryParse(attachment.ref) ?? 0,
            label: attachment.label,
          ),
        ),
      ),
    ),
  );
}
