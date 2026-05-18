import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:bursa_app/backend/models/app_user.dart';
import 'package:bursa_app/backend/services/dashboard_resolver.dart';
import 'package:bursa_app/backend/services/session_service.dart';
import 'package:bursa_app/frontend/theme/app_colors.dart';
import 'package:bursa_app/frontend/screens/auth/role_access_screen.dart';
import 'package:bursa_app/frontend/screens/home_screen.dart';

class ChooseRoleScreen extends StatelessWidget {
  const ChooseRoleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Top gradient background
          Container(
            height: 220,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.greenSurface.withValues(alpha: 0.7),
                  AppColors.background,
                ],
              ),
            ),
          ),

          // Content
          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 24),

                    // Title
                    Text(
                      'Pilih Peran Anda',
                      style: GoogleFonts.inter(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Bergabunglah dengan ekosistem BURSA',
                      style: GoogleFonts.inter(
                        fontSize: 15,
                        fontWeight: FontWeight.w400,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 28),

                    // Petani Card
                    _RoleCard(
                      icon: Icons.agriculture_rounded,
                      iconGradient: const [
                        Color(0xFF34D058),
                        Color(0xFF28A745),
                      ],
                      title: 'Petani',
                      subtitle: 'Jual ke Mitra',
                      description:
                          'Jual sekam padi, tongkol jagung, sisa kayu, dan residu pertanian lainnya ke mitra pengolah terdekat',
                      onTap: () {
                        _handleRoleTap(context, AppRole.farmer);
                      },
                    ),
                    const SizedBox(height: 16),

                    // Mitra Pengolah Card
                    _RoleCard(
                      icon: Icons.groups_rounded,
                      iconGradient: const [
                        Color(0xFF6C6FF2),
                        Color(0xFF5B5FC7),
                      ],
                      title: 'Mitra Pengolah',
                      subtitle: 'Beli Residu & Olah',
                      description:
                          'Beli bahan baku dari petani, olah menjadi biomassa, lalu pasok ke industri',
                      onTap: () {
                        _handleRoleTap(context, AppRole.mitra);
                      },
                    ),
                    const SizedBox(height: 16),

                    // Industri Card
                    _RoleCard(
                      icon: Icons.bar_chart_rounded,
                      iconGradient: const [
                        Color(0xFFB06DD4),
                        Color(0xFF9B4DCA),
                      ],
                      title: 'Industri',
                      subtitle: 'Beli Biomassa',
                      description:
                          'Dapatkan pasokan biomassa olahan dari mitra untuk kebutuhan energi hijau perusahaan',
                      onTap: () {
                        _handleRoleTap(context, AppRole.industri);
                      },
                    ),
                    const SizedBox(height: 32),

                    // Back link
                    Center(
                      child: TextButton.icon(
                        onPressed: () => _goToHome(context),
                        icon: const Icon(
                          Icons.arrow_back,
                          size: 18,
                          color: AppColors.textSecondary,
                        ),
                        label: Text(
                          'Kembali ke Beranda',
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),

      // Bottom Navigation Bar
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 16,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _NavItem(
                  icon: Icons.grid_view_rounded,
                  label: 'Beranda',
                  isActive: false,
                  onTap: () => _goToHome(context),
                ),
                _NavItem(
                  icon: Icons.storefront_rounded,
                  label: 'Pasar',
                  isActive: false,
                  onTap: () => _showRoleMenuMessage(context, 'Pasar'),
                ),
                _NavItem(
                  icon: Icons.eco_rounded,
                  label: 'Dampak',
                  isActive: false,
                  onTap: () => _showRoleMenuMessage(context, 'Dampak'),
                ),
                _NavItem(
                  icon: Icons.person_outline_rounded,
                  label: 'Profil',
                  isActive: false,
                  onTap: () => _showRoleMenuMessage(context, 'Profil'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showRoleMenuMessage(BuildContext context, String menu) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Pilih peran terlebih dahulu untuk membuka menu $menu.'),
      ),
    );
  }

  void _goToHome(BuildContext context) {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
      return;
    }
    navigator.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const HomeScreen()),
      (route) => false,
    );
  }

  Future<void> _handleRoleTap(BuildContext context, AppRole targetRole) async {
    final session = SessionService.instance;
    final user = session.user;

    if (user == null) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => RoleAccessScreen(role: targetRole)),
      );
      return;
    }

    if (user.role == targetRole) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => dashboardForRole(targetRole)),
        (route) => false,
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Akun aktif Anda adalah ${appRoleLabel(user.role)}. Ganti akun dari menu Profil.',
        ),
      ),
    );
  }
}

// ─── Role Card Widget ────────────────────────────────────────────────

class _RoleCard extends StatelessWidget {
  final IconData icon;
  final List<Color> iconGradient;
  final String title;
  final String subtitle;
  final String description;
  final VoidCallback onTap;

  const _RoleCard({
    required this.icon,
    required this.iconGradient,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border, width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header row
            Row(
              children: [
                // Icon with gradient background
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: iconGradient,
                    ),
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: iconGradient.last.withValues(alpha: 0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Icon(icon, color: Colors.white, size: 28),
                ),
                const SizedBox(width: 14),

                // Title & subtitle
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: GoogleFonts.inter(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          fontWeight: FontWeight.w400,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),

                // Arrow
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.arrow_forward,
                    color: AppColors.textSecondary,
                    size: 18,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Description
            Text(
              description,
              style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.w400,
                color: AppColors.textSecondary,
                height: 1.6,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Bottom Nav Item ─────────────────────────────────────────────────

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = isActive ? AppColors.primaryGreen : AppColors.textMuted;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 64,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 4),
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 11,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
