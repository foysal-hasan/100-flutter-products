import 'package:medimate/core/core.dart';

import '../../domain/care.dart';

IconData measureIcon(MeasureKind kind) => switch (kind) {
  MeasureKind.bloodPressure => Icons.speed_rounded,
  MeasureKind.heartRate => Icons.favorite_rounded,
  MeasureKind.glucose => Icons.water_drop_rounded,
  MeasureKind.weight => Icons.monitor_weight_outlined,
  MeasureKind.temperature => Icons.thermostat_rounded,
};

Color measureColor(MeasureKind kind) => switch (kind) {
  MeasureKind.bloodPressure => const Color(0xFF4F6BED),
  MeasureKind.heartRate => const Color(0xFFDB4B6E),
  MeasureKind.glucose => const Color(0xFFC77A12),
  MeasureKind.weight => const Color(0xFF12947F),
  MeasureKind.temperature => const Color(0xFF8B5CF6),
};

IconData contactIcon(ContactKind kind) => switch (kind) {
  ContactKind.doctor => Icons.medical_services_outlined,
  ContactKind.pharmacy => Icons.local_pharmacy_outlined,
};
