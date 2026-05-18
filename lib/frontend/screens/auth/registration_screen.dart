import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:bursa_app/backend/models/app_user.dart';
import 'package:bursa_app/backend/services/dashboard_resolver.dart';
import 'package:bursa_app/backend/services/session_service.dart';
import 'package:bursa_app/frontend/theme/app_colors.dart';

class RegistrationScreen extends StatefulWidget {
  final AppRole initialRole;

  const RegistrationScreen({super.key, required this.initialRole});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _waController = TextEditingController();
  final _organizationController = TextEditingController();

  late AppRole _selectedRole;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _selectedRole = widget.initialRole;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _waController.dispose();
    _organizationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: AppColors.textPrimary,
        title: Text(
          'Registrasi Pengguna',
          style: GoogleFonts.inter(fontWeight: FontWeight.w700),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              'Lengkapi profil untuk mulai menggunakan aplikasi secara personal.',
              style: GoogleFonts.inter(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 18),
            _roleSelector(),
            const SizedBox(height: 14),
            _input(
              controller: _nameController,
              label: 'Nama Lengkap',
              hint: 'Contoh: Budi Santoso',
            ),
            const SizedBox(height: 12),
            _input(
              controller: _waController,
              label: 'Nomor WhatsApp',
              hint: 'Contoh: +62 812 3456 7890',
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 12),
            _input(
              controller: _organizationController,
              label: _selectedRole == AppRole.farmer
                  ? 'Nama Kelompok Tani (Opsional)'
                  : 'Nama Perusahaan',
              hint: _selectedRole == AppRole.farmer
                  ? 'Contoh: Gapoktan Maju'
                  : 'Contoh: PT Bio Energy',
              required: _selectedRole != AppRole.farmer,
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Text(
                'Role akan terkunci di akun ini. Jika ingin role lain, silakan ganti akun.',
                style: GoogleFonts.inter(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                  height: 1.5,
                ),
              ),
            ),
            const SizedBox(height: 22),
            ElevatedButton(
              onPressed: _saving ? null : _submit,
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
                      'Simpan & Lanjutkan',
                      style: GoogleFonts.inter(fontWeight: FontWeight.w700),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _roleSelector() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Peran Aplikasi',
            style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            children: AppRole.values.map((role) {
              final selected = _selectedRole == role;
              return ChoiceChip(
                selected: selected,
                label: Text(appRoleLabel(role)),
                onSelected: (_) => setState(() => _selectedRole = role),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _input({
    required TextEditingController controller,
    required String label,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
    bool required = true,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      validator: (value) {
        final raw = value?.trim() ?? '';
        if (!required && raw.isEmpty) {
          return null;
        }
        if (raw.isEmpty) {
          return '$label wajib diisi';
        }
        return null;
      },
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    setState(() => _saving = true);
    final user = AppUser(
      fullName: _nameController.text.trim(),
      waNumber: _waController.text.trim(),
      organizationName: _organizationController.text.trim(),
      role: _selectedRole,
      rolePin: '0000',
      registeredAt: DateTime.now(),
    );

    await SessionService.instance.register(user);
    if (!mounted) {
      return;
    }
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => dashboardForRole(_selectedRole)),
      (route) => false,
    );
  }
}
