import 'dart:math' as math;
import 'dart:async';
import 'package:sensors_plus/sensors_plus.dart';
import '../models/sensor_data.dart';

class SensorService {
  static final SensorService _instance = SensorService._internal();
  factory SensorService() => _instance;
  SensorService._internal();

  // Stream controllers
  final _sensorDataController = StreamController<SensorData>.broadcast();
  Stream<SensorData> get sensorStream => _sensorDataController.stream;

  // Current values
  double _accelX = 0, _accelY = 0, _accelZ = 9.8;
  double _gyroX = 0, _gyroY = 0, _gyroZ = 0;
  double _speedKmh = 0;

  // Subscriptions
  StreamSubscription? _accelSub;
  StreamSubscription? _gyroSub;

  bool _isMonitoring = false;
  bool get isMonitoring => _isMonitoring;

  void updateSpeed(double speedKmh) {
    _speedKmh = speedKmh;
    _emitData();
  }

  void startMonitoring() {
    if (_isMonitoring) return;
    _isMonitoring = true;

    _accelSub = accelerometerEventStream(
      samplingPeriod: SensorInterval.gameInterval,
    ).listen((AccelerometerEvent event) {
      _accelX = event.x;
      _accelY = event.y;
      _accelZ = event.z;
      _emitData();
    }, onError: (_) {});

    _gyroSub = gyroscopeEventStream(
      samplingPeriod: SensorInterval.gameInterval,
    ).listen((GyroscopeEvent event) {
      _gyroX = event.x;
      _gyroY = event.y;
      _gyroZ = event.z;
    }, onError: (_) {});
  }

  void stopMonitoring() {
    _isMonitoring = false;
    _accelSub?.cancel();
    _gyroSub?.cancel();
  }

  void _emitData() {
    final accelMag = math.sqrt(
      _accelX * _accelX + _accelY * _accelY + _accelZ * _accelZ,
    );
    final gyroMag = math.sqrt(
      _gyroX * _gyroX + _gyroY * _gyroY + _gyroZ * _gyroZ,
    );
    final tiltAngle = math.atan2(
          math.sqrt(_accelX * _accelX + _accelY * _accelY),
          _accelZ.abs(),
        ) *
        180 /
        math.pi;

    final data = SensorData(
      accelerationX: _accelX,
      accelerationY: _accelY,
      accelerationZ: _accelZ,
      accelerationMagnitude: accelMag,
      gyroX: _gyroX,
      gyroY: _gyroY,
      gyroZ: _gyroZ,
      gyroMagnitude: gyroMag,
      speedKmh: _speedKmh,
      tiltAngle: tiltAngle,
      timestamp: DateTime.now(),
    );

    if (!_sensorDataController.isClosed) {
      _sensorDataController.add(data);
    }
  }

  void dispose() {
    stopMonitoring();
    _sensorDataController.close();
  }
}
