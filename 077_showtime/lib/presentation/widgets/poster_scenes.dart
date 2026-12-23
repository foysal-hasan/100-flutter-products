import 'package:showtime/core/core.dart';

import 'poster_ink.dart';
import 'poster_landscapes.dart';
import 'poster_subjects.dart';

void paintScene(Canvas canvas, Size size, String scene, PosterInk ink) =>
    switch (scene) {
      'city' => paintCity(canvas, size, ink),
      'lantern' => paintLantern(canvas, size, ink),
      'rail' => paintRail(canvas, size, ink),
      'whale' => paintWhale(canvas, size, ink),
      'house' => paintHouse(canvas, size, ink),
      'kitchen' => paintKitchen(canvas, size, ink),
      'storm' => paintStorm(canvas, size, ink),
      'island' => paintIsland(canvas, size, ink),
      'moon' => paintMoon(canvas, size, ink),
      _ => paintRings(canvas, size, ink),
    };
