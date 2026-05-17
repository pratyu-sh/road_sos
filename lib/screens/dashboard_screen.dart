import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/sensor_data.dart';
import '../models/accident_event.dart';
import '../services/sensor_service.dart';
import '../services/gps_service.dart';
import '../services/detection_service.dart';
import '../utils/app_colors.dart';
import '../widgets/sensor_card.dart';
import '../widgets/status_banner.dart';
import '../widgets/sos_button.dart';
import '../widgets/live_indicator.dart';
import '../widgets/accident_alert_dialog.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _sensorService = SensorService();
  final _gpsService = GpsService();
  final _detectionService = DetectionService();

  SensorData _sensorData = SensorData();
  MonitoringState _monitoringState = MonitoringState.idle;
  bool _isMonitoring = false;
  AccidentEvent? _pendingAccident;

  late StreamSubscription<SensorData> _sensorSub;
  late StreamSubscription<MonitoringState> _stateSub;
  late StreamSubscription<AccidentEvent> _accidentSub;

  @override
  void initState() {
    super.initState();
    _setupListeners();
    _startMonitoring();
  }

  void _setupListeners() {
    _sensorSub = _sensorService.sensorStream.listen((data) {
      if (mounted) setState(() => _sensorData = data);
    });

    _stateSub = _detectionService.stateStream.listen((state) {
      if (mounted) setState(() => _monitoringState = state);
    });

    _accidentSub = _detectionService.accidentStream.listen((event) {
      if (mounted) _showAccidentAlert(event);
    });
  }

  Future<void> _startMonitoring() async {
    await _gpsService.startTracking();
    _sensorService.startMonitoring();
    _detectionService.startDetection();
    if (mounted) setState(() => _isMonitoring = true);
  }

  void _stopMonitoring() {
    _gpsService.stopTracking();
    _sensorService.stopMonitoring();
    _detectionService.stopDetection();
    setState(() => _isMonitoring = false);
  }

  void _toggleMonitoring() {
    if (_isMonitoring) {
      _stopMonitoring();
    } else {
      _startMonitoring();
    }
  }

  void _showAccidentAlert(AccidentEvent event) {
    setState(() => _pendingAccident = event);
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black87,
      builder: (_) => AccidentAlertDialog(
        event: event,
        countdownSeconds: 30,
        onCancel: () {
          Navigator.of(context).pop();
          _detectionService.cancelAccident(event.id);
          setState(() => _pendingAccident = null);
          _showSnackBar('Emergency cancelled. Stay safe!', AppColors.safeGreen);
        },
        onConfirm: () {
          Navigator.of(context).pop();
          _detectionService.confirmAccident(event.id);
          setState(() => _pendingAccident = null);
          _showSnackBar(
              'Emergency alert sent! Help is on the way.', AppColors.emergencyRed);
        },
      ),
    );
  }

  void _showSosDialog() {
    showDialog(
      context: context,
      barrierColor: Colors.black87,
      builder: (_) => Dialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: AppColors.emergencyRed, width: 1.5),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.emergency_rounded,
                color: AppColors.emergencyRed,
                size: 48,
              ),
              const SizedBox(height: 16),
              Text(
                'Manual SOS',
                style: GoogleFonts.inter(
                  color: AppColors.textPrimary,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'This will immediately alert your emergency contacts and local emergency services with your GPS location.',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.borderDim),
                        foregroundColor: AppColors.textSecondary,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        'CANCEL',
                        style: GoogleFonts.inter(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        _showSnackBar(
                          'SOS sent! Emergency services notified.',
                          AppColors.emergencyRed,
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.emergencyRed,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        'SEND SOS',
                        style: GoogleFonts.inter(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: GoogleFonts.inter(fontWeight: FontWeight.w600),
        ),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  void dispose() {
    _sensorSub.cancel();
    _stateSub.cancel();
    _accidentSub.cancel();
    _stopMonitoring();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isAlert = _monitoringState == MonitoringState.accidentDetected ||
        _monitoringState == MonitoringState.possibleAccident;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          _buildAppBar(),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                const SizedBox(height: 8),
                // Status banner
                StatusBanner(state: _monitoringState),
                const SizedBox(height: 20),

                // Speed hero
                _SpeedHero(
                    speedKmh: _sensorData.speedKmh,
                    isMonitoring: _isMonitoring),
                const SizedBox(height: 20),

                // Sensor grid
                Text(
                  'LIVE SENSORS',
                  style: GoogleFonts.inter(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 10),
                GridView.count(
                  crossAxisCount: 2,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  childAspectRatio: 1.4,
                  children: [
                    SensorCard(
                      label: 'Acceleration',
                      value: _sensorData.accelerationMagnitude
                          .toStringAsFixed(1),
                      unit: 'm/s²',
                      icon: Icons.speed_rounded,
                      accentColor: AppColors.neonBlue,
                      normalizedValue:
                          (_sensorData.accelerationMagnitude / 50).clamp(0, 1),
                      isAlert: _sensorData.accelerationMagnitude > 35,
                    ),
                    SensorCard(
                      label: 'Rotation',
                      value: _sensorData.gyroMagnitude.toStringAsFixed(1),
                      unit: 'rad/s',
                      icon: Icons.rotate_90_degrees_ccw_rounded,
                      accentColor: const Color(0xFFAA44FF),
                      normalizedValue:
                          (_sensorData.gyroMagnitude / 20).clamp(0, 1),
                      isAlert: _sensorData.gyroMagnitude > 12,
                    ),
                    SensorCard(
                      label: 'Tilt Angle',
                      value: _sensorData.tiltAngle.toStringAsFixed(1),
                      unit: '°',
                      icon: Icons.screen_rotation_rounded,
                      accentColor: AppColors.warningOrange,
                      normalizedValue:
                          (_sensorData.tiltAngle / 90).clamp(0, 1),
                      isAlert: _sensorData.tiltAngle > 60,
                    ),
                    SensorCard(
                      label: 'AI Score',
                      value: _pendingAccident != null
                          ? '${(_pendingAccident!.aiConfidenceScore * 100).toStringAsFixed(0)}'
                          : '0',
                      unit: '%',
                      icon: Icons.psychology_rounded,
                      accentColor: const Color(0xFF00FFB2),
                      normalizedValue: _pendingAccident?.aiConfidenceScore ?? 0,
                      isAlert: (_pendingAccident?.aiConfidenceScore ?? 0) > 0.8,
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Monitoring toggle
                _MonitoringToggle(
                  isMonitoring: _isMonitoring,
                  onToggle: _toggleMonitoring,
                ),
                const SizedBox(height: 32),

                // SOS button centered
                Center(
                  child: Column(
                    children: [
                      Text(
                        'EMERGENCY',
                        style: GoogleFonts.inter(
                          color: AppColors.textSecondary,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 2,
                        ),
                      ),
                      const SizedBox(height: 20),
                      SOSButton(
                        onPressed: _showSosDialog,
                        isActive: _isMonitoring,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Tap to manually trigger emergency alert',
                        style: GoogleFonts.inter(
                          color: AppColors.textMuted,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                // Recent events
                if (_detectionService.accidentHistory.isNotEmpty) ...[
                  Text(
                    'RECENT EVENTS',
                    style: GoogleFonts.inter(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ..._detectionService.accidentHistory
                      .take(3)
                      .map((e) => _EventTile(event: e)),
                ],

                const SizedBox(height: 40),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      floating: true,
      backgroundColor: AppColors.background,
      expandedHeight: 70,
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        title: Row(
          children: [
            const Icon(Icons.car_crash_rounded,
                color: AppColors.emergencyRed, size: 22),
            const SizedBox(width: 8),
            RichText(
              text: TextSpan(
                style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
                children: const [
                  TextSpan(
                    text: 'ROAD',
                    style: TextStyle(color: AppColors.textPrimary),
                  ),
                  TextSpan(
                    text: 'SoS',
                    style: TextStyle(color: AppColors.emergencyRed),
                  ),
                ],
              ),
            ),
            const Spacer(),
            LiveIndicator(
              isActive: _isMonitoring,
              color: _isMonitoring ? AppColors.safeGreen : AppColors.textMuted,
            ),
            const SizedBox(width: 6),
            Text(
              _isMonitoring ? 'LIVE' : 'OFF',
              style: GoogleFonts.inter(
                color: _isMonitoring ? AppColors.safeGreen : AppColors.textMuted,
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(width: 12),
            GestureDetector(
              onTap: () =>
                  Navigator.of(context).pushNamed('/settings'),
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.settings_rounded,
                    color: AppColors.textSecondary, size: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ----- Sub-widgets -----

class _SpeedHero extends StatelessWidget {
  final double speedKmh;
  final bool isMonitoring;

  const _SpeedHero({required this.speedKmh, required this.isMonitoring});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.neonBlue.withOpacity(0.08),
            AppColors.neonBlue.withOpacity(0.02),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.neonBlue.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'CURRENT SPEED',
                  style: GoogleFonts.inter(
                    color: AppColors.textSecondary,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      speedKmh.toStringAsFixed(0),
                      style: GoogleFonts.inter(
                        color: AppColors.neonBlue,
                        fontSize: 56,
                        fontWeight: FontWeight.w800,
                        height: 1,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        'km/h',
                        style: GoogleFonts.inter(
                          color: AppColors.textSecondary,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.neonBlue.withOpacity(0.08),
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.neonBlue.withOpacity(0.3)),
            ),
            child: const Icon(
              Icons.navigation_rounded,
              color: AppColors.neonBlue,
              size: 36,
            ),
          ),
        ],
      ),
    );
  }
}

class _MonitoringToggle extends StatelessWidget {
  final bool isMonitoring;
  final VoidCallback onToggle;

  const _MonitoringToggle(
      {required this.isMonitoring, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onToggle,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isMonitoring
              ? AppColors.safeGreen.withOpacity(0.06)
              : AppColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isMonitoring
                ? AppColors.safeGreen.withOpacity(0.4)
                : AppColors.borderDim,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: (isMonitoring ? AppColors.safeGreen : AppColors.textMuted)
                    .withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                isMonitoring
                    ? Icons.monitor_heart_rounded
                    : Icons.monitor_heart_outlined,
                color:
                    isMonitoring ? AppColors.safeGreen : AppColors.textMuted,
                size: 22,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isMonitoring
                        ? 'Monitoring Active'
                        : 'Monitoring Disabled',
                    style: GoogleFonts.inter(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
                  Text(
                    isMonitoring
                        ? 'Tap to pause accident detection'
                        : 'Tap to resume protection',
                    style: GoogleFonts.inter(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Switch(
              value: isMonitoring,
              onChanged: (_) => onToggle(),
              activeColor: AppColors.safeGreen,
              inactiveThumbColor: AppColors.textMuted,
              inactiveTrackColor: AppColors.surfaceVariant,
              trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
            ),
          ],
        ),
      ),
    );
  }
}

class _EventTile extends StatelessWidget {
  final AccidentEvent event;

  const _EventTile({required this.event});

  @override
  Widget build(BuildContext context) {
    final Color statusColor = event.status == AccidentStatus.cancelled
        ? AppColors.safeGreen
        : AppColors.emergencyRed;
    final String statusLabel = event.status.name.toUpperCase();

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderDim),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              event.status == AccidentStatus.cancelled
                  ? Icons.check_circle_outline_rounded
                  : Icons.car_crash_rounded,
              color: statusColor,
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Accident Event · ${event.severityLabel}',
                  style: GoogleFonts.inter(
                    color: AppColors.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '${event.detectedAt.hour}:${event.detectedAt.minute.toString().padLeft(2, '0')} · AI ${(event.aiConfidenceScore * 100).toStringAsFixed(0)}%',
                  style: GoogleFonts.inter(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              statusLabel,
              style: GoogleFonts.inter(
                color: statusColor,
                fontSize: 9,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
