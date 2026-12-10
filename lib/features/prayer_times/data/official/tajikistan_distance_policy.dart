/// Configurable distance thresholds for Tajikistan region matching.
class TajikistanDistancePolicy {
  const TajikistanDistancePolicy({
    this.autoApplyMaxKm = 30,
    this.approximateMaxKm = 80,
  });

  final double autoApplyMaxKm;
  final double approximateMaxKm;

  bool autoApply(double distanceKm) => distanceKm <= autoApplyMaxKm;

  bool approximate(double distanceKm) =>
      distanceKm > autoApplyMaxKm && distanceKm <= approximateMaxKm;

  bool requiresConfirmation(double distanceKm) => distanceKm > approximateMaxKm;
}
