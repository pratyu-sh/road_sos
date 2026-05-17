import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/app_colors.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  double _accelThreshold = 35.0;
  double _gyroThreshold = 12.0;
  double _minSpeed = 20.0;
  int _countdownSeconds = 30;
  bool _voiceSos = false;
  bool _autoCall911 = false;
  bool _shareLocation = true;

  final List<Map<String, String>> _contacts = [
    {'name': 'Jane Doe', 'phone': '+1 555-0101', 'relation': 'Spouse'},
    {'name': 'John Smith', 'phone': '+1 555-0102', 'relation': 'Parent'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.surfaceVariant,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.arrow_back_ios_new_rounded,
                color: AppColors.textPrimary, size: 16),
          ),
        ),
        title: Text(
          'Settings',
          style: GoogleFonts.inter(
              color: AppColors.textPrimary, fontWeight: FontWeight.w700),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Detection thresholds
          _SectionHeader(
            icon: Icons.tune_rounded,
            label: 'Detection Thresholds',
            color: AppColors.neonBlue,
          ),
          const SizedBox(height: 12),
          _SliderTile(
            label: 'Impact Threshold',
            value: _accelThreshold,
            min: 15,
            max: 80,
            unit: 'm/s²',
            onChanged: (v) => setState(() => _accelThreshold = v),
            color: AppColors.neonBlue,
          ),
          _SliderTile(
            label: 'Rotation Threshold',
            value: _gyroThreshold,
            min: 5,
            max: 30,
            unit: 'rad/s',
            onChanged: (v) => setState(() => _gyroThreshold = v),
            color: const Color(0xFFAA44FF),
          ),
          _SliderTile(
            label: 'Min. Speed for Detection',
            value: _minSpeed,
            min: 5,
            max: 60,
            unit: 'km/h',
            onChanged: (v) => setState(() => _minSpeed = v),
            color: AppColors.warningOrange,
          ),
          const SizedBox(height: 20),

          // SOS settings
          _SectionHeader(
            icon: Icons.emergency_rounded,
            label: 'SOS Settings',
            color: AppColors.emergencyRed,
          ),
          const SizedBox(height: 12),
          _SliderTile(
            label: 'Alert Countdown',
            value: _countdownSeconds.toDouble(),
            min: 10,
            max: 60,
            unit: 'sec',
            divisions: 10,
            onChanged: (v) => setState(() => _countdownSeconds = v.toInt()),
            color: AppColors.emergencyRed,
          ),
          _ToggleTile(
            label: 'Voice SOS Activation',
            subtitle: 'Say "SOS" to trigger emergency',
            icon: Icons.mic_rounded,
            value: _voiceSos,
            color: AppColors.neonBlue,
            onChanged: (v) => setState(() => _voiceSos = v),
          ),
          _ToggleTile(
            label: 'Auto-Call Emergency',
            subtitle: 'Automatically dial 112 on crash',
            icon: Icons.phone_rounded,
            value: _autoCall911,
            color: AppColors.emergencyRed,
            onChanged: (v) => setState(() => _autoCall911 = v),
          ),
          _ToggleTile(
            label: 'Live Location Sharing',
            subtitle: 'Share GPS coordinates with contacts',
            icon: Icons.location_on_rounded,
            value: _shareLocation,
            color: AppColors.safeGreen,
            onChanged: (v) => setState(() => _shareLocation = v),
          ),
          const SizedBox(height: 20),

          // Emergency contacts
          _SectionHeader(
            icon: Icons.people_rounded,
            label: 'Emergency Contacts',
            color: AppColors.safeGreen,
          ),
          const SizedBox(height: 12),
          ..._contacts.map((c) => _ContactTile(contact: c)),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () => _showAddContactDialog(),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.neonBlue,
              side: const BorderSide(color: AppColors.neonBlue, width: 1),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: const Icon(Icons.add_rounded, size: 18),
            label: Text(
              'Add Contact',
              style: GoogleFonts.inter(fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(height: 24),

          // App info
          _SectionHeader(
            icon: Icons.info_outline_rounded,
            label: 'About',
            color: AppColors.textSecondary,
          ),
          const SizedBox(height: 12),
          _InfoTile(
            label: 'Version',
            value: '1.0.0',
            icon: Icons.verified_rounded,
          ),
          _InfoTile(
            label: 'AI Model',
            value: 'ROADSoS v1 (Local)',
            icon: Icons.psychology_rounded,
          ),
          _InfoTile(
            label: 'Firebase',
            value: 'Not Connected',
            icon: Icons.cloud_off_rounded,
            valueColor: AppColors.textMuted,
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  void _showAddContactDialog() {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Add Emergency Contact',
          style: GoogleFonts.inter(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _TextField(controller: nameCtrl, hint: 'Full name'),
            const SizedBox(height: 12),
            _TextField(
                controller: phoneCtrl,
                hint: 'Phone number',
                keyboardType: TextInputType.phone),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel',
                style: GoogleFonts.inter(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () {
              if (nameCtrl.text.isNotEmpty) {
                setState(() => _contacts.add({
                      'name': nameCtrl.text,
                      'phone': phoneCtrl.text,
                      'relation': 'Contact'
                    }));
                Navigator.pop(context);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.neonBlue,
              foregroundColor: Colors.black,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: Text('Add', style: GoogleFonts.inter(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}

// ---- sub-widgets -----

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _SectionHeader({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: color, size: 16),
        const SizedBox(width: 8),
        Text(
          label.toUpperCase(),
          style: GoogleFonts.inter(
            color: color,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.5,
          ),
        ),
      ],
    );
  }
}

class _SliderTile extends StatelessWidget {
  final String label;
  final double value;
  final double min;
  final double max;
  final String unit;
  final int? divisions;
  final ValueChanged<double> onChanged;
  final Color color;

  const _SliderTile({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.unit,
    required this.onChanged,
    required this.color,
    this.divisions,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderDim),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: GoogleFonts.inter(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                ),
              ),
              Text(
                '${value.toStringAsFixed(0)} $unit',
                style: GoogleFonts.inter(
                  color: color,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          SliderTheme(
            data: SliderThemeData(
              activeTrackColor: color,
              inactiveTrackColor: AppColors.borderDim,
              thumbColor: color,
              overlayColor: color.withOpacity(0.12),
              trackHeight: 3,
              thumbShape:
                  const RoundSliderThumbShape(enabledThumbRadius: 6),
            ),
            child: Slider(
              value: value,
              min: min,
              max: max,
              divisions: divisions,
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }
}

class _ToggleTile extends StatelessWidget {
  final String label;
  final String subtitle;
  final IconData icon;
  final bool value;
  final Color color;
  final ValueChanged<bool> onChanged;

  const _ToggleTile({
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.value,
    required this.color,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.inter(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                Text(
                  subtitle,
                  style: GoogleFonts.inter(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: color,
            inactiveThumbColor: AppColors.textMuted,
            inactiveTrackColor: AppColors.surfaceVariant,
            trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
          ),
        ],
      ),
    );
  }
}

class _ContactTile extends StatelessWidget {
  final Map<String, String> contact;

  const _ContactTile({required this.contact});

  @override
  Widget build(BuildContext context) {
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
          CircleAvatar(
            radius: 20,
            backgroundColor: AppColors.neonBlue.withOpacity(0.12),
            child: Text(
              contact['name']![0],
              style: GoogleFonts.inter(
                color: AppColors.neonBlue,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  contact['name']!,
                  style: GoogleFonts.inter(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                Text(
                  '${contact['phone']} · ${contact['relation']}',
                  style: GoogleFonts.inter(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded,
              color: AppColors.textMuted, size: 20),
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color? valueColor;

  const _InfoTile({
    required this.label,
    required this.value,
    required this.icon,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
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
          Icon(icon, color: AppColors.textSecondary, size: 18),
          const SizedBox(width: 12),
          Text(
            label,
            style: GoogleFonts.inter(
              color: AppColors.textSecondary,
              fontSize: 14,
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: GoogleFonts.inter(
              color: valueColor ?? AppColors.textPrimary,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}

class _TextField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final TextInputType keyboardType;

  const _TextField({
    required this.controller,
    required this.hint,
    this.keyboardType = TextInputType.text,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      style: GoogleFonts.inter(color: AppColors.textPrimary),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.inter(color: AppColors.textMuted),
        filled: true,
        fillColor: AppColors.background,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.borderDim),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.borderDim),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.neonBlue),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
    );
  }
}
