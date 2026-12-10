import 'package:taqwa_academy/features/home/data/home_continue_service.dart';

/// Normalized learning progress (0–1) from the last opened material.
double homeLearningProgress(HomeContinueMaterial? material) {
  if (material == null) return 0;
  return material.progress.clamp(0.0, 1.0);
}
