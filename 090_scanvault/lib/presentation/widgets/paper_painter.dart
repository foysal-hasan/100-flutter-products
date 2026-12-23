import 'dart:ui' as ui;

import 'package:scanvault/core/core.dart';

import '../../domain/document.dart';

const deskColor = Color(0xFF6B4F3A);
const _paper = Color(0xFFF4EFE3);
const _ink = Color(0xFF2B2F33);

/// Draws a sheet with [lines] on it. The layout is computed on a 300 by 400
/// grid and scaled, so thumbnails and full pages look alike.
void paintSheet(
  Canvas canvas,
  Size size, {
  required List<String> lines,
  required DocumentKind kind,
}) {
  final rect = Offset.zero & size;
  canvas
    ..drawRect(rect, Paint()..color = _paper)
    // Uneven light, as in a real photo.
    ..drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0x00000000), Color(0x1A3A2A12)],
        ).createShader(rect),
    )
    ..save()
    ..scale(size.width / 300, size.height / 400);
  _SheetWriter(canvas, kind).write(lines);
  canvas.restore();
}

class _SheetWriter {
  _SheetWriter(this.canvas, this.kind);

  final Canvas canvas;
  final DocumentKind kind;
  double _y = 26;

  bool get _isNote => kind == DocumentKind.note;
  bool get _isReceipt => kind == DocumentKind.receipt;

  double get _left => _isNote ? 48 : 26;
  double get _right => 274;

  void write(List<String> lines) {
    if (_isNote) _ruling();
    final isCard = lines.firstOrNull == '@card';
    if (isCard) return _card(lines.skip(1).toList());
    for (final line in lines) {
      if (_y > 384) return;
      _line(line);
    }
  }

  void _line(String line) {
    if (line == '---') {
      canvas.drawLine(
        Offset(_left, _y + 4),
        Offset(_right, _y + 4),
        Paint()
          ..color = _ink.withValues(alpha: 0.45)
          ..strokeWidth = 1,
      );
      _y += 13;
      return;
    }
    if (line.isEmpty) {
      _y += _isNote ? 22 : 10;
      return;
    }
    final isHeading = line.startsWith('# ');
    final body = isHeading ? line.substring(2) : line;
    final style = _style(isHeading: isHeading);
    final parts = body.split(' | ');
    if (parts.length == 2) {
      final right = _layout(parts[1], style, 110);
      final left = _layout(parts[0], style, _right - _left - right.width - 8);
      left.paint(canvas, Offset(_left, _y));
      right.paint(canvas, Offset(_right - right.width, _y));
      _advance(left.height);
      return;
    }
    final painter = _layout(body, style, _right - _left);
    final isCentred = _isReceipt && _y < 78;
    painter.paint(
      canvas,
      Offset(isCentred ? 150 - painter.width / 2 : _left, _y),
    );
    _advance(painter.height, isHeading: isHeading);
  }

  void _advance(double height, {bool isHeading = false}) {
    if (_isNote) {
      // Notes sit on the ruled lines.
      _y += (height / 22).ceil() * 22;
    } else {
      _y += height + (isHeading ? 9 : 5);
    }
  }

  TextStyle _style({required bool isHeading}) => TextStyle(
    fontFamily: BrandFont.dmSans.family,
    color: _isNote ? const Color(0xFF27408B) : _ink,
    fontSize: isHeading
        ? (_isNote ? 17 : 18)
        : _isNote
        ? 14
        : 11.5,
    fontWeight: isHeading ? FontWeight.w700 : FontWeight.w400,
    fontStyle: _isNote ? FontStyle.italic : null,
    height: _isNote ? 1.25 : 1.32,
  );

  static TextPainter _layout(String text, TextStyle style, double width) =>
      TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: ui.TextDirection.ltr,
      )..layout(maxWidth: width);

  void _ruling() {
    final rule = Paint()
      ..color = const Color(0x5590A9C9)
      ..strokeWidth = 1;
    for (var y = 45.0; y < 400; y += 22) {
      canvas.drawLine(Offset(0, y), Offset(300, y), rule);
    }
    canvas.drawLine(
      const Offset(38, 0),
      const Offset(38, 400),
      Paint()
        ..color = const Color(0x88E07A7A)
        ..strokeWidth = 1,
    );
  }

  /// A plastic card with a portrait, centred on the sheet.
  void _card(List<String> lines) {
    const card = Rect.fromLTWH(22, 116, 256, 164);
    final shape = RRect.fromRectAndRadius(card, const Radius.circular(12));
    canvas
      ..drawRRect(
        shape.shift(const Offset(0, 3)),
        Paint()..color = const Color(0x33000000),
      )
      ..drawRRect(
        shape,
        Paint()
          ..shader = const LinearGradient(
            colors: [Color(0xFFCFE6DF), Color(0xFFB9CFE8)],
          ).createShader(card),
      )
      ..drawRRect(
        RRect.fromLTRBR(36, 154, 98, 232, const Radius.circular(6)),
        Paint()..color = const Color(0xFF7C97A8),
      )
      ..save()
      ..clipRRect(RRect.fromLTRBR(36, 154, 98, 232, const Radius.circular(6)))
      ..drawCircle(
        const Offset(67, 184),
        14,
        Paint()..color = const Color(0xFFF0D9C4),
      )
      ..drawOval(
        const Rect.fromLTWH(42, 204, 50, 48),
        Paint()..color = const Color(0xFF2F5D62),
      )
      ..restore();
    var y = 126.0;
    for (final line in lines) {
      final isHeading = line.startsWith('# ');
      final painter = _layout(
        isHeading ? line.substring(2).toUpperCase() : line,
        TextStyle(
          fontFamily: BrandFont.dmSans.family,
          color: const Color(0xFF17333A),
          fontSize: isHeading ? 13 : 10.5,
          fontWeight: isHeading ? FontWeight.w700 : FontWeight.w500,
          letterSpacing: isHeading ? 1.2 : 0,
        ),
        isHeading ? 226 : 156,
      );
      painter.paint(canvas, Offset(isHeading ? 36 : 110, y));
      y += isHeading ? 30 : painter.height + 6;
    }
    // Machine-readable strip.
    for (var i = 0; i < 2; i++) {
      canvas.drawLine(
        Offset(36, 250.0 + i * 12),
        Offset(264, 250.0 + i * 12),
        Paint()
          ..color = const Color(0x6617333A)
          ..strokeWidth = 4,
      );
    }
  }
}
