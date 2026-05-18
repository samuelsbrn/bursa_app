import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:bursa_app/backend/services/profile_realtime_service.dart';
import 'package:bursa_app/frontend/theme/app_colors.dart';

class ProfileFeatureField {
  final String keyName;
  final String label;
  final String hint;
  final bool required;
  final TextInputType keyboardType;
  final List<TextInputFormatter> inputFormatters;
  final String initialValue;

  const ProfileFeatureField({
    required this.keyName,
    required this.label,
    required this.hint,
    this.required = true,
    this.keyboardType = TextInputType.text,
    this.inputFormatters = const <TextInputFormatter>[],
    this.initialValue = '',
  });
}

class ProfileFeatureToggle {
  final String keyName;
  final String label;
  final String helper;
  final bool defaultValue;

  const ProfileFeatureToggle({
    required this.keyName,
    required this.label,
    required this.helper,
    this.defaultValue = false,
  });
}

class ProfileFeatureScreen extends StatefulWidget {
  final IconData icon;
  final String title;
  final String description;
  final List<ProfileFeatureField> fields;
  final List<ProfileFeatureToggle> toggles;
  final String saveLabel;

  const ProfileFeatureScreen({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    this.fields = const <ProfileFeatureField>[],
    this.toggles = const <ProfileFeatureToggle>[],
    this.saveLabel = 'Simpan Perubahan',
  });

  @override
  State<ProfileFeatureScreen> createState() => _ProfileFeatureScreenState();
}

class _ProfileFeatureScreenState extends State<ProfileFeatureScreen> {
  final _formKey = GlobalKey<FormState>();
  final _controllers = <String, TextEditingController>{};
  final _toggleValues = <String, bool>{};
  final _debounceTimers = <String, Timer>{};
  bool _saving = false;
  DateTime? _syncedAt;

  @override
  void initState() {
    super.initState();
    final service = ProfileRealtimeService.instance;
    for (final field in widget.fields) {
      final initial = service.text(field.keyName, fallback: field.initialValue);
      _controllers[field.keyName] = TextEditingController(text: initial);
    }
    for (final toggle in widget.toggles) {
      _toggleValues[toggle.keyName] = service.flag(
        toggle.keyName,
        fallback: toggle.defaultValue,
      );
    }
    _syncedAt = service.lastUpdatedAt();
  }

  @override
  void dispose() {
    _debounceTimers.forEach((_, timer) => timer.cancel());
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        title: Text(
          widget.title,
          style: GoogleFonts.inter(fontWeight: FontWeight.w700),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    widget.icon,
                    size: 24,
                    color: AppColors.industriPrimaryPurple,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.description,
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _syncLabel(),
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (widget.fields.isNotEmpty) ...[
              const SizedBox(height: 16),
              _buildFieldsCard(),
            ],
            if (widget.toggles.isNotEmpty) ...[
              const SizedBox(height: 16),
              _buildTogglesCard(),
            ],
            if (widget.fields.isEmpty && widget.toggles.isEmpty) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: Text(
                  'Belum ada input untuk fitur ini.',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _saving ? null : _saveAll,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.industriPrimaryPurple,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: _saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(
                      widget.saveLabel,
                      style: GoogleFonts.inter(fontWeight: FontWeight.w700),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFieldsCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          for (int i = 0; i < widget.fields.length; i++) ...[
            _buildField(widget.fields[i]),
            if (i != widget.fields.length - 1) const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }

  Widget _buildField(ProfileFeatureField field) {
    final controller = _controllers[field.keyName]!;
    return TextFormField(
      controller: controller,
      keyboardType: field.keyboardType,
      inputFormatters: field.inputFormatters,
      onChanged: (value) => _scheduleAutoSave(field.keyName, value),
      decoration: InputDecoration(
        labelText: field.label,
        hintText: field.hint,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      validator: (value) {
        if (!field.required) {
          return null;
        }
        if ((value ?? '').trim().isEmpty) {
          return '${field.label} wajib diisi';
        }
        return null;
      },
    );
  }

  Widget _buildTogglesCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: List.generate(widget.toggles.length * 2 - 1, (index) {
          if (index.isOdd) {
            return const Divider(height: 1, color: AppColors.divider);
          }
          final toggle = widget.toggles[index ~/ 2];
          final value = _toggleValues[toggle.keyName] ?? toggle.defaultValue;
          return SwitchListTile.adaptive(
            value: value,
            onChanged: (nextValue) =>
                _onToggleChanged(toggle.keyName, nextValue),
            title: Text(
              toggle.label,
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            subtitle: Text(
              toggle.helper,
              style: GoogleFonts.inter(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          );
        }),
      ),
    );
  }

  void _scheduleAutoSave(String key, String value) {
    _debounceTimers[key]?.cancel();
    _debounceTimers[key] = Timer(const Duration(milliseconds: 500), () async {
      await ProfileRealtimeService.instance.setText(key, value);
      if (!mounted) {
        return;
      }
      setState(
        () => _syncedAt = ProfileRealtimeService.instance.lastUpdatedAt(),
      );
    });
  }

  Future<void> _onToggleChanged(String key, bool value) async {
    setState(() => _toggleValues[key] = value);
    await ProfileRealtimeService.instance.setFlag(key, value);
    if (!mounted) {
      return;
    }
    setState(() => _syncedAt = ProfileRealtimeService.instance.lastUpdatedAt());
  }

  Future<void> _saveAll() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    for (final timer in _debounceTimers.values) {
      timer.cancel();
    }

    setState(() => _saving = true);
    final textValues = <String, String>{};
    _controllers.forEach((key, controller) {
      textValues[key] = controller.text.trim();
    });

    await ProfileRealtimeService.instance.setTexts(textValues);
    await ProfileRealtimeService.instance.setFlags(_toggleValues);
    if (!mounted) {
      return;
    }
    setState(() {
      _saving = false;
      _syncedAt = ProfileRealtimeService.instance.lastUpdatedAt();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Perubahan tersimpan real-time.')),
    );
  }

  String _syncLabel() {
    final syncedAt = _syncedAt;
    if (syncedAt == null) {
      return 'Belum ada sinkronisasi.';
    }
    return 'Tersinkron ${_twoDigits(syncedAt.day)}/${_twoDigits(syncedAt.month)}/${syncedAt.year} '
        '${_twoDigits(syncedAt.hour)}:${_twoDigits(syncedAt.minute)}:${_twoDigits(syncedAt.second)}';
  }

  String _twoDigits(int value) {
    return value.toString().padLeft(2, '0');
  }
}
