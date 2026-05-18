import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:bursa_app/backend/models/app_user.dart';
import 'package:bursa_app/backend/services/profile_realtime_service.dart';
import 'package:bursa_app/backend/services/session_service.dart';
import 'package:bursa_app/frontend/theme/app_colors.dart';
import 'package:bursa_app/frontend/screens/choose_role_screen.dart';
import 'package:bursa_app/frontend/screens/common/profile_account_settings_screen.dart';
import 'package:bursa_app/frontend/screens/common/profile_feature_screen.dart';

class FarmerProfileTab extends StatelessWidget {
  const FarmerProfileTab({super.key});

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
                    _buildSectionTitle('Informasi Pribadi'),
                    const SizedBox(height: 14),
                    _buildInfoCard(context),
                    const SizedBox(height: 28),
                    _buildSectionTitle('Pengaturan'),
                    const SizedBox(height: 14),
                    _buildMenuGroup(context, [
                      _MenuItem(
                        Icons.account_balance_outlined,
                        'Rekening Bank',
                      ),
                      _MenuItem(Icons.notifications_outlined, 'Notifikasi'),
                      _MenuItem(Icons.settings_outlined, 'Pengaturan Akun'),
                    ]),
                    const SizedBox(height: 28),
                    _buildSectionTitle('Bantuan & Dukungan'),
                    const SizedBox(height: 14),
                    _buildMenuGroup(context, [
                      _MenuItem(Icons.menu_book_outlined, 'Panduan & Tutorial'),
                      _MenuItem(Icons.help_outline, 'Pusat Bantuan'),
                      _MenuItem(Icons.shield_outlined, 'Kebijakan Privasi'),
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
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1E8F38), Color(0xFF2DB84B)],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Profil Saya',
            style: GoogleFonts.inter(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Kelola informasi dan pengaturan akun Anda',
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
                  color: AppColors.primaryGreen,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    _avatarInitials(),
                    style: GoogleFonts.inter(
                      fontSize: 24,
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
                        _fullName(),
                        style: GoogleFonts.inter(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(
                        Icons.verified,
                        color: AppColors.primaryGreen,
                        size: 18,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _memberSinceLabel(),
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
                      'Total Transaksi',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '12',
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
                      'Total Pendapatan',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '3.5jt',
                      style: GoogleFonts.inter(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primaryGreen,
                      ),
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
            'Lokasi',
            _location(),
            false,
            onTap: () => _editRealtimeText(
              context,
              title: 'Lokasi',
              keyName: 'farmer.location',
              initialValue: _location(),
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
            'Nomor Telepon',
            _waNumber(),
            false,
            onTap: () => _copyValue(context, 'Nomor Telepon', _waNumber()),
          ),
          const Divider(
            color: AppColors.divider,
            height: 1,
            indent: 56,
            endIndent: 16,
          ),
          _infoRow(
            Icons.email_outlined,
            'Email',
            _emailPlaceholder(),
            true,
            onTap: () => _copyValue(context, 'Email', _emailPlaceholder()),
          ),
        ],
      ),
    );
  }

  String _fullName() {
    return SessionService.instance.user?.fullName ?? 'Pengguna';
  }

  String _waNumber() {
    return SessionService.instance.user?.waNumber ?? '-';
  }

  String _location() {
    return ProfileRealtimeService.instance.text(
      'farmer.location',
      fallback: 'Karawang, Jawa Barat',
    );
  }

  String _emailPlaceholder() {
    final user = SessionService.instance.user;
    if (user == null || user.fullName.isEmpty) {
      return 'email@pengguna.com';
    }
    final normalized = user.fullName.toLowerCase().replaceAll(' ', '.');
    return '$normalized@bursa.app';
  }

  String _memberSinceLabel() {
    final user = SessionService.instance.user;
    if (user == null) {
      return 'Bergabung sejak -';
    }
    return 'Role: ${appRoleLabel(user.role)}';
  }

  String _avatarInitials() {
    final name = _fullName().trim();
    if (name.isEmpty || name == 'Pengguna') {
      return 'P';
    }
    final parts = name
        .split(RegExp(r'\s+'))
        .where((e) => e.isNotEmpty)
        .toList();
    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }
    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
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
    return InkWell(
      onTap: () => _openMenuFeature(context, icon, label),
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
      onTap: () =>
          _copyValue(context, 'Versi Aplikasi', 'BioMasa Nusantara 1.0.0'),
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
              'BioMasa Nusantara',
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
      case 'Rekening Bank':
        return 'Kelola data rekening untuk pencairan hasil penjualan residu ke mitra.';
      case 'Notifikasi':
        return 'Atur preferensi notifikasi transaksi, pesanan, dan promo.';
      case 'Pengaturan Akun':
        return 'Perbarui informasi akun dan preferensi keamanan profil Anda.';
      case 'Panduan & Tutorial':
        return 'Akses panduan penggunaan aplikasi BURSA langkah demi langkah.';
      case 'Pusat Bantuan':
        return 'Lihat FAQ dan solusi cepat untuk kendala akun maupun transaksi.';
      case 'Kebijakan Privasi':
        return 'Pelajari bagaimana data akun Anda dikelola dan dilindungi.';
      default:
        return 'Fitur ini tersedia untuk membantu pengelolaan profil Anda.';
    }
  }

  List<ProfileFeatureField> _featureFields(String title) {
    switch (title) {
      case 'Rekening Bank':
        return [
          ProfileFeatureField(
            keyName: 'farmer.bank_name',
            label: 'Nama Bank',
            hint: 'Contoh: BCA',
          ),
          ProfileFeatureField(
            keyName: 'farmer.bank_account_name',
            label: 'Nama Pemilik Rekening',
            hint: 'Contoh: Budi Santoso',
          ),
          ProfileFeatureField(
            keyName: 'farmer.bank_account_number',
            label: 'Nomor Rekening',
            hint: 'Contoh: 1234567890',
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          ),
        ];
      case 'Pusat Bantuan':
        return const [
          ProfileFeatureField(
            keyName: 'farmer.help_topic',
            label: 'Topik Bantuan',
            hint: 'Contoh: Kendala pencairan',
          ),
          ProfileFeatureField(
            keyName: 'farmer.help_contact',
            label: 'Nomor Kontak Cadangan',
            hint: 'Contoh: +62 8xx xxxx xxxx',
            required: false,
            keyboardType: TextInputType.phone,
          ),
        ];
      default:
        return const [];
    }
  }

  List<ProfileFeatureToggle> _featureToggles(String title) {
    switch (title) {
      case 'Notifikasi':
        return const [
          ProfileFeatureToggle(
            keyName: 'farmer.notify.transaction',
            label: 'Notifikasi Transaksi',
            helper: 'Info penawaran mitra dan pembayaran masuk.',
            defaultValue: true,
          ),
          ProfileFeatureToggle(
            keyName: 'farmer.notify.order',
            label: 'Notifikasi Pesanan',
            helper: 'Update status pickup dan penjualan ke mitra.',
            defaultValue: true,
          ),
          ProfileFeatureToggle(
            keyName: 'farmer.notify.promo',
            label: 'Notifikasi Promo',
            helper: 'Info promo dan program mitra.',
          ),
        ];
      case 'Panduan & Tutorial':
        return const [
          ProfileFeatureToggle(
            keyName: 'farmer.guide.quick_tips',
            label: 'Tampilkan Tips Cepat',
            helper: 'Tampilkan panduan singkat saat membuka fitur baru.',
            defaultValue: true,
          ),
        ];
      case 'Kebijakan Privasi':
        return const [
          ProfileFeatureToggle(
            keyName: 'farmer.privacy.accepted',
            label: 'Setuju Kebijakan Privasi',
            helper: 'Persetujuan pemrosesan data untuk layanan BURSA.',
            defaultValue: true,
          ),
          ProfileFeatureToggle(
            keyName: 'farmer.privacy.analytics',
            label: 'Izinkan Analitik Penggunaan',
            helper: 'Bantu peningkatan kualitas aplikasi.',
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
