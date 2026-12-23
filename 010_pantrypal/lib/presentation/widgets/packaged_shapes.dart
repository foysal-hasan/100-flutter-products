part of 'product_art.dart';

extension _PackagedShapes on _Pen {
  void carton(int body, int accent) {
    shape(const [(26, 30), (38, 12), (62, 12), (74, 30)], accent);
    box(38, 4, 24, 9, accent);
    box(26, 30, 48, 70, body);
    box(26, 54, 48, 26, accent, 0);
    box(64, 30, 10, 70, 0x14000000, 2);
    dot(50, 67, 8, 0xFFFFFFFF);
  }

  void pot() {
    shape(const [(20, 40), (80, 40), (72, 100), (28, 100)], 0xFFFDFDFB);
    shape(const [(22.5, 58), (77.5, 58), (74, 84), (26, 84)], 0xFF7DB9E0);
    box(16, 30, 68, 12, 0xFF4C8FD0, 5);
    dot(50, 71, 9, 0xFFFFFFFF);
    dot(47, 70, 4, 0xFF4B59A8);
    dot(54, 72, 4, 0xFF6A78C4);
  }

  void eggs() {
    for (final (x, y, c) in const [
      (22.0, 44.0, 0xFFF1D2B0),
      (42.0, 40.0, 0xFFFBEBD8),
      (62.0, 44.0, 0xFFE8BE95),
    ]) {
      oval(x - 8, y - 4, 28, 36, c);
      oval(x - 2, y + 2, 8, 11, 0x66FFFFFF);
    }
    box(6, 64, 88, 36, 0xFF9AA79B, 8);
    for (var i = 0; i < 4; i++) {
      oval(10 + i * 21.0, 58, 18, 18, 0xFF9AA79B);
    }
    box(6, 82, 88, 4, 0x1A000000, 0);
  }

  void butter() {
    box(8, 60, 84, 40, 0xFFFFE28A, 5);
    box(8, 60, 58, 40, 0xFFF4F1E6, 5);
    box(8, 73, 58, 13, 0xFF3F8F66, 0);
    for (final x in const [72.0, 80.0]) {
      canvas.drawLine(Offset(x, 64), Offset(x, 96), line(0x33B98A1C, 2));
    }
  }

  void cheese() {
    shape(const [(6, 72), (84, 38), (96, 56), (96, 72)], 0xFFFFD257);
    box(6, 70, 90, 30, 0xFFF6B62D, 3);
    for (final (x, y, r) in const [
      (28.0, 85.0, 6.0),
      (56.0, 80.0, 4.5),
      (74.0, 90.0, 6.0),
      (66.0, 58.0, 5.0),
    ]) {
      dot(x, y, r, 0xFFDF9A1A);
    }
  }

  void tray(int flesh, int detail) {
    box(4, 58, 92, 42, 0xFFDDE4E3, 8);
    box(10, 52, 80, 38, flesh, 14);
    for (var i = 0; i < 4; i++) {
      canvas.drawArc(
        Rect.fromLTWH(18 + i * 16.0, 56, 14, 28),
        -1.2,
        2.4,
        false,
        line(detail, 3.4),
      );
    }
    box(4, 84, 92, 16, 0xFFC7D1CF, 6);
    box(58, 74, 28, 16, 0xFFFFFFFF, 3);
    box(62, 79, 18, 2.5, 0xFF8A9490, 1);
    box(62, 84, 12, 2.5, 0xFF8A9490, 1);
  }

  void bag() {
    shape(const [(24, 22), (76, 22), (82, 100), (18, 100)], 0xFFCF9F68);
    shape(const [
      (24, 22),
      (76, 22),
      (74, 10),
      (68, 15),
      (62, 9),
      (56, 15),
      (50, 9),
      (44, 15),
      (38, 9),
      (32, 15),
      (26, 10),
    ], 0xFFB98750);
    box(30, 42, 40, 36, 0xFFFFF6E6, 6);
    leaf(50, 72, -1.57, 22, 0xFF4E9B63);
    leaf(50, 70, -0.7, 15, 0xFF7DBB72);
    leaf(50, 70, -2.4, 15, 0xFF7DBB72);
  }

  void pasta() {
    box(18, 8, 64, 92, 0xFF2F7F9E, 5);
    box(18, 8, 64, 14, 0xFF246780, 5);
    canvas.drawCircle(const Offset(50, 60), 22, fill(0xFFFFF3D6));
    for (final (x, y, a) in const [
      (38.0, 54.0, 0.5),
      (54.0, 50.0, -0.6),
      (44.0, 68.0, -0.2),
      (58.0, 66.0, 0.9),
    ]) {
      canvas
        ..save()
        ..translate(x, y)
        ..rotate(a);
      box(-8, -3.5, 17, 7, 0xFFEDB341, 2);
      box(-8, -3.5, 3, 7, 0xFFC98A20, 1);
      canvas.restore();
    }
    box(30, 28, 40, 5, 0xCCFFFFFF, 2);
  }

  void tin() {
    box(20, 28, 60, 72, 0xFFB9C4C6, 6);
    box(20, 40, 60, 46, 0xFFE05A3E, 0);
    oval(20, 20, 60, 18, 0xFFDCE4E5);
    oval(27, 23, 46, 11, 0xFFAEBABC);
    canvas.drawCircle(const Offset(50, 63), 14, fill(0xFFFFF3D6));
    dot(45, 61, 5, 0xFFE9B65A);
    dot(55, 63, 5, 0xFFD99E3C);
    dot(49, 69, 5, 0xFFF0C67A);
    box(70, 28, 10, 72, 0x16000000, 4);
  }

  void jar() {
    box(28, 14, 44, 14, 0xFF8A4B2C, 4);
    box(22, 28, 56, 72, 0xFFC9703A, 12);
    box(28, 34, 7, 58, 0x44FFFFFF, 4);
    box(22, 50, 56, 30, 0xFFFFF6E6, 0);
    box(34, 58, 32, 4, 0xFF8A4B2C, 2);
    box(40, 67, 20, 3.5, 0xFFC9A184, 2);
  }

  void frozen() {
    shape(const [(18, 18), (82, 18), (88, 100), (12, 100)], 0xFF67B7DC);
    box(16, 12, 68, 10, 0xFF4596C0, 2);
    canvas.drawCircle(const Offset(50, 60), 22, fill(0xFFEAF7FD));
    for (var i = 0; i < 3; i++) {
      final d = Offset.fromDirection(i * math.pi / 3 + 0.52, 15);
      canvas.drawLine(
        const Offset(50, 60) - d,
        const Offset(50, 60) + d,
        line(0xFF4596C0, 3.4),
      );
    }
    dot(50, 60, 4, 0xFF4596C0);
  }

  void pack() {
    box(10, 46, 80, 54, 0xFFEBC07A, 10);
    box(10, 60, 80, 24, 0xFF3E9B6E, 0);
    canvas.drawCircle(const Offset(50, 72), 16, fill(0xFFFFF3DC));
    canvas.drawCircle(const Offset(50, 72), 11, fill(0xFFE6B565));
  }

  void soap() {
    box(42, 6, 22, 7, 0xFF33454E, 3);
    box(46, 10, 8, 16, 0xFF33454E, 0);
    box(36, 24, 28, 10, 0xFF33454E, 3);
    box(26, 34, 48, 66, 0xFF5CC4A6, 12);
    box(34, 54, 32, 30, 0xFFFFFFFF, 6);
    dot(45, 67, 5, 0x995CC4A6);
    dot(54, 72, 7, 0x665CC4A6);
    dot(56, 61, 3.5, 0x995CC4A6);
  }

  void roll() {
    box(22, 18, 56, 82, 0xFFF7F5EF, 4);
    oval(22, 8, 56, 22, 0xFFE8E4D9);
    oval(41, 14, 18, 9, 0xFFB9915E);
    for (final (x, y) in const [
      (34.0, 46.0),
      (56.0, 40.0),
      (44.0, 66.0),
      (66.0, 62.0),
      (34.0, 84.0),
      (60.0, 86.0),
    ]) {
      dot(x, y, 3, 0xFFA9CDBB);
    }
  }
}
