import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/detection_service.dart';
import '../utils/app_colors.dart';

class StatusBanner extends StatefulWidget {
  final MonitoringState state;

  const StatusBanner({super.key, required this.state});

  @override
  State<StatusBanner> createState() => _StatusBannerState();
}

class _StatusBannerState extends State<StatusBanner>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  _StatusInfo _getInfo() {
    switch (widget.state) {
      case MonitoringState.idle:
        return _StatusInfo(
          label: 'INACTIVE',
          sublabel: 'Monitoring is off',
          color: AppColors.textSecondary,
          icon: Icons.radio_button_unchecked_rounded,
          pulse: false,
        );
      case MonitoringState.monitoring:
        return _StatusInfo(
          label: 'SAFE DRIVING',
          sublabel: 'Live monitoring active',
          color: AppColors.safeGreen,
          icon: Icons.shield_rounded,
          pulse: true,
        );
      case MonitoringState.possibleAccident:
        return _StatusInfo(
          label: 'ALERT',
          sublabel: 'Unusual motion detected',
          color: AppColors.warningOrange,
          icon: Icons.warning_amber_rounded,
          pulse: true,
        );
      case MonitoringState.accidentDetected:
        return _StatusInfo(
          label: 'ACCIDENT DETECTED',
          sublabel: 'Emergency protocol active',
          color: AppColors.emergencyRed,
          icon: Icons.local_hospital_rounded,
          pulse: true,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final info = _getInfo();

    return AnimatedBuilder(
      animation: _pulseAnim,
      builder: (context, child) {
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          decoration: BoxDecoration(
            color: info.color.withOpacity(0.08),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: info.color.withOpacity(
                info.pulse ? _pulseAnim.value : 0.4,
              ),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: info.color.withOpacity(
                  info.pulse ? _pulseAnim.value * 0.2 : 0.05,
                ),
                blurRadius: 20,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: info.color.withOpacity(
                    info.pulse ? _pulseAnim.value : 1.0,
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: info.color.withOpacity(0.5),
                      blurRadius: 8,
                      spreadRadius: 2,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Icon(info.icon, color: info.color, size: 20),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    info.label,
                    style: GoogleFonts.inter(
                      color: info.color,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.5,
                    ),
                  ),
                  Text(
                    info.sublabel,
                    style: GoogleFonts.inter(
                      color: info.color.withOpacity(0.65),
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _StatusInfo {
  final String label;
  final String sublabel;
  final Color color;
  final IconData icon;
  final bool pulse;

  const _StatusInfo({
    required this.label,
    required this.sublabel,
    required this.color,
    required this.icon,
    required this.pulse,
  });
}
