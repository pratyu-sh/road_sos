import 'dart:async';
import 'dart:math' as math;
import '../models/sensor_data.dart';
import '../models/accident_event.dart';
import 'sensor_service.dart';
import 'gps_service.dart';

enum MonitoringState { idle, monitoring, possibleAccident, accidentDetected }

class DetectionService {
  static final DetectionService _instance = DetectionService._internal();
  factory DetectionService() => _instance;
  DetectionService._internal();

  // Detection thresholds
  static const double _accelThreshold = 35.0; // m/s²
  static const double _gyroThreshold = 12.0;  // rad/s
  static const double _minSpeedBefore = 20.0; // km/h
  static const double _maxSpeedAfter = 5.0;   // km/h
  static const double _tiltThreshold = 60.0;  // degrees

  final _stateController =
      StreamController<MonitoringState>.broadcast();
  final _accidentController =
      StreamController<AccidentEvent>.broadcast();

  Stream<MonitoringState> get stateStream => _stateController.stream;
  Stream<AccidentEvent> get accidentStream => _accidentController.stream;

  MonitoringState _currentState = MonitoringState.idle;
  MonitoringState get currentState => _currentState;

  // Rolling history for speed comparison
  final List<double> _speedHistory = [];
  static const int _historySize = 20;

  StreamSubscription<SensorData>? _sensorSub;
  bool _detectionEnabled = true;
  int _suppressionFrames = 0;

  final List<AccidentEvent> accidentHistory = [];

  void startDetection() {
    _currentState = MonitoringState.monitoring;
    _emitState();

    _sensorSub = SensorService().sensorStream.listen(_processSensorData);
  }

  void stopDetection() {
    _currentState = MonitoringState.idle;
    _emitState();
    _sensorSub?.cancel();
  }

  void _processSensorData(SensorData data) {
    if (!_detectionEnabled) return;

    // Track speed history
    _speedHistory.add(data.speedKmh);
    if (_speedHistory.length > _historySize) {
      _speedHistory.removeAt(0);
    }

    if (_suppressionFrames > 0) {
      _suppressionFrames--;
      return;
    }

    final previousSpeed = _speedHistory.length >= 10
        ? _speedHistory[_speedHistory.length - 10]
        : data.speedKmh;

    final bool highAcceleration =
        data.accelerationMagnitude > _accelThreshold;
    final bool highRotation = data.gyroMagnitude > _gyroThreshold;
    final bool suddenSpeedDrop =
        previousSpeed > _minSpeedBefore && data.speedKmh < _maxSpeedAfter;
    final bool severeTilt = data.tiltAngle > _tiltThreshold;

    // AI-based scoring
    double score = 0;
    if (highAcceleration)
      score += (data.accelerationMagnitude / _accelThreshold) * 0.4;
    if (highRotation) score += (data.gyroMagnitude / _gyroThreshold) * 0.3;
    if (suddenSpeedDrop) score += 0.4;
    if (severeTilt) score += 0.2;

    // Primary detection logic
    final bool crashDetected =
        data.accelerationMagnitude > 40 &&
        data.gyroMagnitude > 15 &&
        previousSpeed > 50 &&
        data.speedKmh < 10;

    if (crashDetected || score > 0.85) {
      _triggerAccidentDetection(data, previousSpeed, score.clamp(0, 1));
    } else if (highAcceleration || highRotation) {
      if (_currentState == MonitoringState.monitoring) {
        _currentState = MonitoringState.possibleAccident;
        _emitState();
        // Reset to monitoring after 2 seconds if no crash
        Future.delayed(const Duration(seconds: 2), () {
          if (_currentState == MonitoringState.possibleAccident) {
            _currentState = MonitoringState.monitoring;
            _emitState();
          }
        });
      }
    }
  }

  void _triggerAccidentDetection(
    SensorData data,
    double previousSpeed,
    double confidenceScore,
  ) {
    _suppressionFrames = 50; // Suppress for ~5 seconds

    final speedDrop = math.max(0.0, previousSpeed - data.speedKmh);
    final severity = AccidentEvent.calculateSeverity(
      acceleration: data.accelerationMagnitude,
      rotation: data.gyroMagnitude,
      speedDrop: speedDrop,
    );

    final position = GpsService().lastPosition;

    final event = AccidentEvent(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      detectedAt: DateTime.now(),
      latitude: position?.latitude ?? 0,
      longitude: position?.longitude ?? 0,
      accelerationAtImpact: data.accelerationMagnitude,
      rotationAtImpact: data.gyroMagnitude,
      speedBeforeImpact: previousSpeed,
      speedAfterImpact: data.speedKmh,
      severity: severity,
      aiConfidenceScore: confidenceScore,
    );

    accidentHistory.insert(0, event);
    _currentState = MonitoringState.accidentDetected;
    _emitState();
    _accidentController.add(event);
  }

  void cancelAccident(String eventId) {
    final idx = accidentHistory.indexWhere((e) => e.id == eventId);
    if (idx != -1) {
      accidentHistory[idx].status = AccidentStatus.cancelled;
    }
    _currentState = MonitoringState.monitoring;
    _emitState();
  }

  void confirmAccident(String eventId) {
    final idx = accidentHistory.indexWhere((e) => e.id == eventId);
    if (idx != -1) {
      accidentHistory[idx].status = AccidentStatus.confirmed;
    }
  }

  void _emitState() {
    if (!_stateController.isClosed) {
      _stateController.add(_currentState);
    }
  }

  void dispose() {
    stopDetection();
    _stateController.close();
    _accidentController.close();
  }
}
