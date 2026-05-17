import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/accident_event.dart';
import '../services/detection_service.dart';
import '../utils/app_colors.dart';

class AccidentAlertDialog extends StatefulWidget {
  final AccidentEvent event;
  final int countdownSeconds;
  final VoidCallback onCancel;
  final VoidCallback onConfirm;

  const AccidentAlertDialog({
    super.key,
    required this.event,
    this.countdownSeconds = 30,
    required this.onCancel,
    required this.onConfirm,
  });

  @override
  State<AccidentAlertDialog> createState() => _AccidentAlertDialogState();
}

class _AccidentAlertDialogState extends State<AccidentAlertDialog>
    with SingleTickerProviderStateMixin {
  late AnimationController _flashController;
  late Animation<double> _flashAnim;
  late Timer _countdownTimer;
  late int _secondsLeft;

  @override
  void initState() {
    super.initState();
    _secondsLeft = widget.countdownSeconds;

    _flashController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..repeat(reverse: true);
    _flashAnim = CurvedAnimation(
      parent: _flashController,
      curve: Curves.easeInOut,
    );

    // Vibrate
    HapticFeedback.heavyImpact();
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) HapticFeedback.heavyImpact();
    });
    Future.delayed(const Duration(milliseconds: 1000), () {
      if (mounted) HapticFeedback.heavyImpact();
    });

    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsLeft <= 1) {
        timer.cancel();
        widget.onConfirm();
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  @override
  void dispose() {
    _flashController.dispose();
    _countdownTimer.cancel();
    super.dispose();
  }

  Color get _severityColor {
    switch (widget.event.severity) {
      case AccidentSeverity.low:
        return AppColors.warningOrange;
      case AccidentSeverity.medium:
        return AppColors.warningOrange;
      case AccidentSeverity.high:
        return AppColors.emergencyRed;
      case AccidentSeverity.critical:
        return AppColors.emergencyRed;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _flashAnim,
      builder: (context, child) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.all(20),
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: _severityColor.withOpacity(
                  0.4 + _flashAnim.value * 0.6,
                ),
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: _severityColor.withOpacity(
                    _flashAnim.value * 0.3,
                  ),
                  blurRadius: 40,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: child,
          ),
        );
      },
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.emergencyRed.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.car_crash_rounded,
                    color: AppColors.emergencyRed,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ACCIDENT DETECTED',
                        style: GoogleFonts.inter(
                          color: AppColors.emergencyRed,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1,
                        ),
                      ),
                      Text(
                        'Severity: ${widget.event.severityLabel}',
                        style: GoogleFonts.inter(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Countdown
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.emergencyRed,
                  width: 3,
                ),
                color: AppColors.emergencyRed.withOpacity(0.1),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '$_secondsLeft',
                    style: GoogleFonts.inter(
                      color: AppColors.emergencyRed,
                      fontSize: 36,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    'seconds',
                    style: GoogleFonts.inter(
                      color: AppColors.textSecondary,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Emergency services will be contacted\nautomatically if you don\'t respond.',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 8),

            // Sensor values
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _ValueChip(
                    label: 'Impact',
                    value: '${widget.event.accelerationAtImpact.toStringAsFixed(1)} m/s²',
                  ),
                  _ValueChip(
                    label: 'Speed Δ',
                    value: '${(widget.event.speedBeforeImpact - widget.event.speedAfterImpact).toStringAsFixed(0)} km/h',
                  ),
                  _ValueChip(
                    label: 'AI Score',
                    value: '${(widget.event.aiConfidenceScore * 100).toStringAsFixed(0)}%',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: widget.onCancel,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.safeGreen,
                      side: const BorderSide(
                          color: AppColors.safeGreen, width: 1.5),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      "I'M OKAY",
                      style: GoogleFonts.inter(
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: widget.onConfirm,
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
                      style: GoogleFonts.inter(
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ValueChip extends StatelessWidget {
  final String label;
  final String value;

  const _ValueChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: GoogleFonts.inter(
            color: AppColors.textPrimary,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.inter(
            color: AppColors.textSecondary,
            fontSize: 10,
          ),
        ),
      ],
    );
  }
}
