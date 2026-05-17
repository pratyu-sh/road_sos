class SensorData {
  final double accelerationX;
  final double accelerationY;
  final double accelerationZ;
  final double accelerationMagnitude;
  final double gyroX;
  final double gyroY;
  final double gyroZ;
  final double gyroMagnitude;
  final double speedKmh;
  final double tiltAngle;
  final DateTime timestamp;

  SensorData({
    this.accelerationX = 0,
    this.accelerationY = 0,
    this.accelerationZ = 0,
    this.accelerationMagnitude = 0,
    this.gyroX = 0,
    this.gyroY = 0,
    this.gyroZ = 0,
    this.gyroMagnitude = 0,
    this.speedKmh = 0,
    this.tiltAngle = 0,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  SensorData copyWith({
    double? accelerationX,
    double? accelerationY,
    double? accelerationZ,
    double? accelerationMagnitude,
    double? gyroX,
    double? gyroY,
    double? gyroZ,
    double? gyroMagnitude,
    double? speedKmh,
    double? tiltAngle,
    DateTime? timestamp,
  }) {
    return SensorData(
      accelerationX: accelerationX ?? this.accelerationX,
      accelerationY: accelerationY ?? this.accelerationY,
      accelerationZ: accelerationZ ?? this.accelerationZ,
      accelerationMagnitude:
          accelerationMagnitude ?? this.accelerationMagnitude,
      gyroX: gyroX ?? this.gyroX,
      gyroY: gyroY ?? this.gyroY,
      gyroZ: gyroZ ?? this.gyroZ,
      gyroMagnitude: gyroMagnitude ?? this.gyroMagnitude,
      speedKmh: speedKmh ?? this.speedKmh,
      tiltAngle: tiltAngle ?? this.tiltAngle,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  @override
  String toString() =>
      'SensorData(accel: ${accelerationMagnitude.toStringAsFixed(2)}, '
      'gyro: ${gyroMagnitude.toStringAsFixed(2)}, '
      'speed: ${speedKmh.toStringAsFixed(1)} km/h, '
      'tilt: ${tiltAngle.toStringAsFixed(1)}°)';
}
