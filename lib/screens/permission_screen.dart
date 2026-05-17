import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:permission_handler/permission_handler.dart';
import '../utils/app_colors.dart';

class PermissionScreen extends StatefulWidget {
  const PermissionScreen({super.key});

  @override
  State<PermissionScreen> createState() => _PermissionScreenState();
}

class _PermissionScreenState extends State<PermissionScreen> {
  final Map<_PermItem, bool> _granted = {};
  bool _requesting = false;

  @override
  void initState() {
    super.initState();
    _checkPermissions();
  }

  Future<void> _checkPermissions() async {
    final statuses = await Future.wait([
      Permission.sensors.status,
      Permission.location.status,
      Permission.locationAlways.status,
    ]);
    if (!mounted) return;
    setState(() {
      _granted[_PermItem.sensors] = statuses[0].isGranted;
      _granted[_PermItem.location] = statuses[1].isGranted;
      _granted[_PermItem.bgLocation] = statuses[2].isGranted;
    });
  }

  Future<void> _requestAll() async {
    setState(() => _requesting = true);
    await [
      Permission.sensors,
      Permission.location,
      Permission.locationWhenInUse,
    ].request();
    await _checkPermissions();
    setState(() => _requesting = false);
  }

  bool get _allGranted =>
      _granted[_PermItem.sensors] == true &&
      _granted[_PermItem.location] == true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 32),
              // Icon
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.neonBlue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border:
                      Border.all(color: AppColors.neonBlue.withOpacity(0.3)),
                ),
                child: const Icon(
                  Icons.security_rounded,
                  color: AppColors.neonBlue,
                  size: 40,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Setup Permissions',
                style: GoogleFonts.inter(
                  color: AppColors.textPrimary,
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'ROADSoS needs access to these features to monitor and protect you on the road.',
                style: GoogleFonts.inter(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 36),

              // Permission cards
              _PermCard(
                icon: Icons.sensors_rounded,
                title: 'Motion Sensors',
                subtitle:
                    'Accelerometer & gyroscope for accident detection',
                isGranted: _granted[_PermItem.sensors] ?? false,
              ),
              const SizedBox(height: 12),
              _PermCard(
                icon: Icons.location_on_rounded,
                title: 'Location Access',
                subtitle: 'GPS for speed tracking and emergency location',
                isGranted: _granted[_PermItem.location] ?? false,
              ),
              const SizedBox(height: 12),
              _PermCard(
                icon: Icons.location_searching_rounded,
                title: 'Background Location',
                subtitle: 'Required for monitoring while app is minimized',
                isGranted: _granted[_PermItem.bgLocation] ?? false,
                isOptional: true,
              ),

              const Spacer(),

              // Grant button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _requesting
                      ? null
                      : _allGranted
                          ? () =>
                              Navigator.of(context).pushReplacementNamed('/dashboard')
                          : _requestAll,
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        _allGranted ? AppColors.safeGreen : AppColors.neonBlue,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                  child: _requesting
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.black,
                          ),
                        )
                      : Text(
                          _allGranted ? 'START MONITORING' : 'GRANT PERMISSIONS',
                          style: GoogleFonts.inter(
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                            letterSpacing: 1,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 16),
              Center(
                child: TextButton(
                  onPressed: () =>
                      Navigator.of(context).pushReplacementNamed('/dashboard'),
                  child: Text(
                    'Skip for now',
                    style: GoogleFonts.inter(
                      color: AppColors.textMuted,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum _PermItem { sensors, location, bgLocation }

class _PermCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool isGranted;
  final bool isOptional;

  const _PermCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.isGranted,
    this.isOptional = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isGranted
              ? AppColors.safeGreen.withOpacity(0.4)
              : AppColors.borderDim,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: (isGranted ? AppColors.safeGreen : AppColors.neonBlue)
                  .withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              color: isGranted ? AppColors.safeGreen : AppColors.neonBlue,
              size: 20,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.inter(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    if (isOptional) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.textMuted.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'Optional',
                          style: GoogleFonts.inter(
                            color: AppColors.textMuted,
                            fontSize: 9,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: GoogleFonts.inter(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Icon(
            isGranted
                ? Icons.check_circle_rounded
                : Icons.radio_button_unchecked,
            color: isGranted ? AppColors.safeGreen : AppColors.textMuted,
            size: 22,
          ),
        ],
      ),
    );
  }
}
