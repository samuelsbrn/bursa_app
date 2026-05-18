import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:bursa_app/backend/models/app_user.dart';
import 'package:bursa_app/backend/services/session_service.dart';
import 'package:bursa_app/frontend/theme/app_colors.dart';

class ProfileAccountSettingsScreen extends StatefulWidget {
  const ProfileAccountSettingsScreen({super.key});

  @override
  State<ProfileAccountSettingsScreen> createState() =>
      _ProfileAccountSettingsScreenState();
}

class _ProfileAccountSettingsScreenState
    extends State<ProfileAccountSettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _waController = TextEditingController();
  final _organizationController = TextEditingController();

  bool _saving = false;
  DateTime? _savedAt;
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    final user = SessionService.instance.user;
    if (user != null) {
      _nameController.text = user.fullName;
      _waController.text = user.waNumber;
      _organizationController.text = user.organizationName;
    }
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _nameController.dispose();
    _waController.dispose();
    _organizationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = SessionService.instance.user;
    final role = user?.role ?? AppRole.farmer;
    final orgLabel = role == AppRole.farmer
        ? 'Kelompok Tani (Opsional)'
        : 'Nama Perusahaan';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        title: Text(
          'Pengaturan Akun',
          style: GoogleFonts.inter(fontWeight: FontWeight.w700),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Text(
                _savedLabel(),
                style: GoogleFonts.inter(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nameController,
              onChanged: (_) => _scheduleAutoSave(),
              decoration: InputDecoration(
                labelText: 'Nama Lengkap',
                hintText: 'Contoh: Budi Santoso',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              validator: (value) {
                if ((value ?? '').trim().isEmpty) {
                  return 'Nama Lengkap wajib diisi';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _waController,
              keyboardType: TextInputType.phone,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9+\s-]')),
              ],
              onChanged: (_) => _scheduleAutoSave(),
              decoration: InputDecoration(
                labelText: 'Nomor WhatsApp',
                hintText: 'Contoh: +62 812 3456 7890',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              validator: (value) {
                if ((value ?? '').trim().isEmpty) {
                  return 'Nomor WhatsApp wajib diisi';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _organizationController,
              onChanged: (_) => _scheduleAutoSave(),
              decoration: InputDecoration(
                labelText: orgLabel,
                hintText: role == AppRole.farmer
                    ? 'Contoh: Gapoktan Maju'
                    : 'Contoh: PT Bio Energy',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              validator: (value) {
                if (role == AppRole.farmer) {
                  return null;
                }
                if ((value ?? '').trim().isEmpty) {
                  return '$orgLabel wajib diisi';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _saving ? null : _saveNow,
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
                      'Simpan Sekarang',
                      style: GoogleFonts.inter(fontWeight: FontWeight.w700),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  void _scheduleAutoSave() {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 700), () {
      _saveNow(showMessage: false);
    });
  }

  Future<void> _saveNow({bool showMessage = true}) async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    setState(() => _saving = true);

    await SessionService.instance.updateProfile(
      fullName: _nameController.text.trim(),
      waNumber: _waController.text.trim(),
      organizationName: _organizationController.text.trim(),
    );

    if (!mounted) {
      return;
    }
    setState(() {
      _saving = false;
      _savedAt = DateTime.now();
    });
    if (showMessage) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Profil akun diperbarui.')));
    }
  }

  String _savedLabel() {
    final savedAt = _savedAt;
    if (savedAt == null) {
      return 'Perubahan profil disimpan otomatis secara real-time saat Anda mengetik.';
    }
    return 'Terakhir tersimpan ${_twoDigits(savedAt.day)}/${_twoDigits(savedAt.month)}/${savedAt.year} '
        '${_twoDigits(savedAt.hour)}:${_twoDigits(savedAt.minute)}:${_twoDigits(savedAt.second)}';
  }

  String _twoDigits(int value) {
    return value.toString().padLeft(2, '0');
  }
}
