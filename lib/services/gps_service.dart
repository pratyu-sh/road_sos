import 'dart:async';
import 'package:geolocator/geolocator.dart';
import 'sensor_service.dart';

class GpsService {
  static final GpsService _instance = GpsService._internal();
  factory GpsService() => _instance;
  GpsService._internal();

  final _positionController =
      StreamController<Position>.broadcast();

  Stream<Position> get positionStream => _positionController.stream;

  StreamSubscription<Position>? _positionSub;
  Position? _lastPosition;
  bool _isTracking = false;
  bool get isTracking => _isTracking;

  Position? get lastPosition => _lastPosition;

  double get currentSpeedKmh {
    if (_lastPosition == null) return 0;
    return (_lastPosition!.speed * 3.6).clamp(0, 300);
  }

  Future<bool> checkAndRequestPermission() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return false;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return false;
    }
    if (permission == LocationPermission.deniedForever) return false;
    return true;
  }

  Future<void> startTracking() async {
    if (_isTracking) return;
    final hasPermission = await checkAndRequestPermission();
    if (!hasPermission) return;

    _isTracking = true;
    const locationSettings = LocationSettings(
      accuracy: LocationAccuracy.bestForNavigation,
      distanceFilter: 0,
    );

    _positionSub = Geolocator.getPositionStream(
      locationSettings: locationSettings,
    ).listen((Position position) {
      _lastPosition = position;
      if (!_positionController.isClosed) {
        _positionController.add(position);
      }
      // Sync speed to sensor service
      SensorService().updateSpeed(position.speed * 3.6);
    }, onError: (_) {});
  }

  void stopTracking() {
    _isTracking = false;
    _positionSub?.cancel();
  }

  Future<Position?> getCurrentPosition() async {
    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
    } catch (e) {
      return null;
    }
  }

  void dispose() {
    stopTracking();
    _positionController.close();
  }
}
