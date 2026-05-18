import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:bursa_app/backend/services/profile_realtime_service.dart';
import 'package:bursa_app/backend/services/session_service.dart';
import 'package:bursa_app/frontend/theme/app_colors.dart';
import 'package:bursa_app/frontend/screens/choose_role_screen.dart';
import 'package:bursa_app/frontend/screens/common/profile_account_settings_screen.dart';
import 'package:bursa_app/frontend/screens/common/contact_screen.dart';
import 'package:bursa_app/frontend/screens/common/profile_feature_screen.dart';

class MitraProfileTab extends StatelessWidget {
  const MitraProfileTab({super.key});

  @override
  Widget build(BuildContext context) {
    final listenable = Listenable.merge([
      SessionService.instance.userNotifier,
      ProfileRealtimeService.instance.revision,
    ]);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: AnimatedBuilder(
        animation: listenable,
        builder: (context, _) => SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 20),
                    _buildProfileCard(),
                    const SizedBox(height: 28),
                    _buildSectionTitle('Informasi Perusahaan'),
                    const SizedBox(height: 14),
                    _buildInfoCard(context),
                    const SizedBox(height: 28),
                    _buildSectionTitle('Pengaturan Mitra'),
                    const SizedBox(height: 14),
                    _buildMenuGroup(context, [
                      _MenuItem(
                        Icons.account_balance_outlined,
                        'Rekening Perusahaan',
                      ),
                      _MenuItem(
                        Icons.verified_outlined,
                        'Sertifikasi & Legalitas',
                      ),
                      _MenuItem(Icons.settings_outlined, 'Pengaturan Akun'),
                    ]),
                    const SizedBox(height: 28),
                    _buildSectionTitle('Bantuan & Dukungan'),
                    const SizedBox(height: 14),
                    _buildMenuGroup(context, [
                      _MenuItem(
                        Icons.headset_mic_outlined,
                        'Hubungi Account Manager',
                      ),
                      _MenuItem(Icons.menu_book_outlined, 'Panduan Platform'),
                    ]),
                    const SizedBox(height: 28),
                    _buildAppInfo(context),
                    const SizedBox(height: 16),
                    _buildLogoutButton(context),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 16,
        left: 20,
        right: 20,
        bottom: 24,
      ),
      decoration: const BoxDecoration(
        color: AppColors.mitraPrimaryBlue,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Profil Perusahaan',
            style: GoogleFonts.inter(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Kelola entitas bisnis dan operasional',
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: Colors.white.withValues(alpha: 0.85),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: const BoxDecoration(
                  color: AppColors.mitraPrimaryBlue,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    _avatarInitials(),
                    style: GoogleFonts.inter(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        _organizationName(),
                        style: GoogleFonts.inter(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(
                        Icons.verified,
                        color: AppColors.mitraPrimaryBlue,
                        size: 18,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _profileSubLabel(),
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Divider(color: AppColors.divider, height: 1),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    Text(
                      'Kapasitas/Bulan',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '10 Ton',
                      style: GoogleFonts.inter(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              Container(width: 1, height: 36, color: AppColors.divider),
              Expanded(
                child: Column(
                  children: [
                    Text(
                      'Rating',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.star,
                          color: AppColors.badgeYellowText,
                          size: 20,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '4.8',
                          style: GoogleFonts.inter(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: AppColors.mitraPrimaryBlue,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _organizationName() {
    final user = SessionService.instance.user;
    if (user == null) {
      return 'Mitra';
    }
    if (user.organizationName.isNotEmpty) {
      return user.organizationName;
    }
    if (user.fullName.isNotEmpty) {
      return user.fullName;
    }
    return 'Mitra';
  }

  String _profileSubLabel() {
    final user = SessionService.instance.user;
    if (user == null) {
      return 'Mitra BURSA';
    }
    return 'Role aktif: Mitra Pengolah';
  }

  String _avatarInitials() {
    final source = _organizationName().trim();
    if (source.isEmpty || source == 'Mitra') {
      return 'M';
    }
    final parts = source
        .split(RegExp(r'\s+'))
        .where((element) => element.isNotEmpty)
        .toList();
    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }
    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
  }

  String _waNumber() {
    return SessionService.instance.user?.waNumber ?? '-';
  }

  String _mainFactoryAddress() {
    return ProfileRealtimeService.instance.text(
      'mitra.main_factory_address',
      fallback: 'Kawasan Industri KIIC, Karawang',
    );
  }

  String _emailPlaceholder() {
    final user = SessionService.instance.user;
    if (user == null || user.organizationName.isEmpty) {
      return 'mitra@bursa.app';
    }
    final normalized = user.organizationName
        .toLowerCase()
        .replaceAll(' ', '')
        .replaceAll(RegExp(r'[^a-z0-9]'), '');
    return '$normalized@bursa.app';
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: GoogleFonts.inter(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
      ),
    );
  }

  Widget _buildInfoCard(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          _infoRow(
            Icons.location_on_outlined,
            'Pabrik Utama',
            _mainFactoryAddress(),
            false,
            onTap: () => _editRealtimeText(
              context,
              title: 'Pabrik Utama',
              keyName: 'mitra.main_factory_address',
              initialValue: _mainFactoryAddress(),
            ),
          ),
          const Divider(
            color: AppColors.divider,
            height: 1,
            indent: 56,
            endIndent: 16,
          ),
          _infoRow(
            Icons.phone_outlined,
            'Kontak Operasional',
            _waNumber(),
            false,
            onTap: () => _copyValue(context, 'Kontak Operasional', _waNumber()),
          ),
          const Divider(
            color: AppColors.divider,
            height: 1,
            indent: 56,
            endIndent: 16,
          ),
          _infoRow(
            Icons.email_outlined,
            'Email Bisnis',
            _emailPlaceholder(),
            true,
            onTap: () =>
                _copyValue(context, 'Email Bisnis', _emailPlaceholder()),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(
    IconData icon,
    String label,
    String value,
    bool isLast, {
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(icon, size: 22, color: AppColors.textMuted),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right,
              size: 20,
              color: AppColors.textMuted,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuGroup(BuildContext context, List<_MenuItem> items) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: List.generate(items.length * 2 - 1, (index) {
          if (index.isOdd) {
            return const Divider(
              color: AppColors.divider,
              height: 1,
              indent: 56,
              endIndent: 16,
            );
          }
          final item = items[index ~/ 2];
          return _menuRow(context, item.icon, item.label);
        }),
      ),
    );
  }

  Widget _menuRow(BuildContext context, IconData icon, String label) {
    final canOpenChat = label == 'Hubungi Account Manager';
    return InkWell(
      onTap: canOpenChat
          ? () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const ContactScreen(
                    recipientName: 'Account Manager BURSA',
                    role: 'Dukungan Mitra',
                    waNumber: '+62 811-9876-5432',
                  ),
                ),
              );
            }
          : () => _openMenuFeature(context, icon, label),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Row(
          children: [
            Icon(icon, size: 22, color: AppColors.textMuted),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            const Icon(
              Icons.chevron_right,
              size: 20,
              color: AppColors.textMuted,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppInfo(BuildContext context) {
    return InkWell(
      onTap: () => _copyValue(
        context,
        'Versi Aplikasi',
        'BioMasa Nusantara for Enterprise 1.0.0',
      ),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            Text(
              'BioMasa Nusantara for Enterprise',
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'Versi 1.0.0',
              style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.w400,
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _copyValue(
    BuildContext context,
    String label,
    String value,
  ) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (!context.mounted) {
      return;
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('$label disalin')));
  }

  Future<void> _editRealtimeText(
    BuildContext context, {
    required String title,
    required String keyName,
    required String initialValue,
  }) async {
    final controller = TextEditingController(text: initialValue);
    final value = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            title,
            style: GoogleFonts.inter(fontWeight: FontWeight.w700),
          ),
          content: TextField(
            controller: controller,
            decoration: InputDecoration(
              hintText: 'Perbarui $title',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, controller.text),
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );
    controller.dispose();
    if (value == null) {
      return;
    }
    await ProfileRealtimeService.instance.setText(keyName, value);
    if (!context.mounted) {
      return;
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('$title diperbarui')));
  }

  void _openMenuFeature(BuildContext context, IconData icon, String title) {
    if (title == 'Pengaturan Akun') {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const ProfileAccountSettingsScreen()),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProfileFeatureScreen(
          icon: icon,
          title: title,
          description: _menuDescription(title),
          fields: _featureFields(title),
          toggles: _featureToggles(title),
        ),
      ),
    );
  }

  String _menuDescription(String title) {
    switch (title) {
      case 'Rekening Perusahaan':
        return 'Kelola rekening pembayaran bisnis untuk transaksi mitra.';
      case 'Sertifikasi & Legalitas':
        return 'Simpan dan kelola dokumen legal perusahaan Anda.';
      case 'Pengaturan Akun':
        return 'Atur preferensi akun mitra dan keamanan akses.';
      case 'Panduan Platform':
        return 'Lihat panduan alur produksi, penawaran, dan distribusi.';
      default:
        return 'Fitur ini tersedia untuk pengelolaan profil mitra Anda.';
    }
  }

  List<ProfileFeatureField> _featureFields(String title) {
    switch (title) {
      case 'Rekening Perusahaan':
        return [
          ProfileFeatureField(
            keyName: 'mitra.bank_name',
            label: 'Nama Bank',
            hint: 'Contoh: Mandiri',
          ),
          ProfileFeatureField(
            keyName: 'mitra.bank_account_name',
            label: 'Nama Rekening',
            hint: 'Contoh: PT Mitra Hijau',
          ),
          ProfileFeatureField(
            keyName: 'mitra.bank_account_number',
            label: 'Nomor Rekening',
            hint: 'Contoh: 1234567890',
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          ),
        ];
      case 'Sertifikasi & Legalitas':
        return const [
          ProfileFeatureField(
            keyName: 'mitra.legal.cert_number',
            label: 'Nomor Sertifikasi',
            hint: 'Contoh: ISO-22000-2026',
          ),
          ProfileFeatureField(
            keyName: 'mitra.legal.doc_contact',
            label: 'PIC Legal',
            hint: 'Contoh: +62 8xx xxxx xxxx',
            keyboardType: TextInputType.phone,
          ),
        ];
      default:
        return const [];
    }
  }

  List<ProfileFeatureToggle> _featureToggles(String title) {
    switch (title) {
      case 'Sertifikasi & Legalitas':
        return const [
          ProfileFeatureToggle(
            keyName: 'mitra.legal.nib_uploaded',
            label: 'NIB Sudah Terunggah',
            helper: 'Status dokumen legal NIB perusahaan.',
          ),
          ProfileFeatureToggle(
            keyName: 'mitra.legal.environmental_permit',
            label: 'Izin Lingkungan Aktif',
            helper: 'Status izin operasional lingkungan.',
          ),
        ];
      case 'Panduan Platform':
        return const [
          ProfileFeatureToggle(
            keyName: 'mitra.guide.quick_tips',
            label: 'Tips Operasional',
            helper: 'Tampilkan tips di halaman produksi dan pasar.',
            defaultValue: true,
          ),
        ];
      default:
        return const [];
    }
  }

  Widget _buildLogoutButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: () async {
          await SessionService.instance.clearSession();
          if (!context.mounted) {
            return;
          }
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const ChooseRoleScreen()),
            (route) => false,
          );
        },
        icon: const Icon(Icons.logout, size: 18, color: Colors.red),
        label: Text(
          'Ganti Akun',
          style: GoogleFonts.inter(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: Colors.red,
          ),
        ),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
          side: const BorderSide(color: Colors.red, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }
}

class _MenuItem {
  final IconData icon;
  final String label;
  const _MenuItem(this.icon, this.label);
}
