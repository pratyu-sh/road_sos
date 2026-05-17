enum AccidentSeverity { low, medium, high, critical }

enum AccidentStatus { detected, confirmed, cancelled, dispatched }

class AccidentEvent {
  final String id;
  final DateTime detectedAt;
  final double latitude;
  final double longitude;
  final double accelerationAtImpact;
  final double rotationAtImpact;
  final double speedBeforeImpact;
  final double speedAfterImpact;
  final AccidentSeverity severity;
  AccidentStatus status;
  final double aiConfidenceScore;

  AccidentEvent({
    required this.id,
    required this.detectedAt,
    required this.latitude,
    required this.longitude,
    required this.accelerationAtImpact,
    required this.rotationAtImpact,
    required this.speedBeforeImpact,
    required this.speedAfterImpact,
    required this.severity,
    this.status = AccidentStatus.detected,
    this.aiConfidenceScore = 0.0,
  });

  String get severityLabel {
    switch (severity) {
      case AccidentSeverity.low:
        return 'Low';
      case AccidentSeverity.medium:
        return 'Medium';
      case AccidentSeverity.high:
        return 'High';
      case AccidentSeverity.critical:
        return 'Critical';
    }
  }

  static AccidentSeverity calculateSeverity({
    required double acceleration,
    required double rotation,
    required double speedDrop,
  }) {
    final score = (acceleration / 100) + (rotation / 50) + (speedDrop / 100);
    if (score > 2.5) return AccidentSeverity.critical;
    if (score > 1.5) return AccidentSeverity.high;
    if (score > 0.8) return AccidentSeverity.medium;
    return AccidentSeverity.low;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'detectedAt': detectedAt.toIso8601String(),
        'latitude': latitude,
        'longitude': longitude,
        'accelerationAtImpact': accelerationAtImpact,
        'rotationAtImpact': rotationAtImpact,
        'speedBeforeImpact': speedBeforeImpact,
        'speedAfterImpact': speedAfterImpact,
        'severity': severity.name,
        'status': status.name,
        'aiConfidenceScore': aiConfidenceScore,
      };
}
