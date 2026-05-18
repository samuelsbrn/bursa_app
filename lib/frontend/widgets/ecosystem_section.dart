import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:bursa_app/frontend/screens/choose_role_screen.dart';
import 'package:bursa_app/frontend/theme/app_colors.dart';

class EcosystemSection extends StatelessWidget {
  const EcosystemSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Text(
              'Ekosistem BURSA',
              style: GoogleFonts.inter(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Petani Card
          _EcosystemCard(
            icon: Icons.agriculture_rounded,
            title: 'Petani',
            subtitle: 'Jual sisa pertanian dengan mudah',
            gradientColors: const [
              AppColors.petaniGradientStart,
              AppColors.petaniGradientEnd,
            ],
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ChooseRoleScreen()),
              );
            },
          ),
          const SizedBox(height: 12),

          // Mitra Pengolah Card
          _EcosystemCard(
            icon: Icons.groups_rounded,
            title: 'Mitra Pengolah',
            subtitle: 'Olah & distribusi biomassa',
            gradientColors: const [
              AppColors.mitraGradientStart,
              AppColors.mitraGradientEnd,
            ],
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ChooseRoleScreen()),
              );
            },
          ),
          const SizedBox(height: 12),

          // Industri Card
          _EcosystemCard(
            icon: Icons.bar_chart_rounded,
            title: 'Industri',
            subtitle: 'Beli biomassa berkualitas',
            gradientColors: const [
              AppColors.industriGradientStart,
              AppColors.industriGradientEnd,
            ],
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ChooseRoleScreen()),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _EcosystemCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final List<Color> gradientColors;
  final VoidCallback onTap;

  const _EcosystemCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.gradientColors,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: gradientColors,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: gradientColors.last.withValues(alpha: 0.3),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            // Icon container
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: Colors.white, size: 26),
            ),
            const SizedBox(width: 16),

            // Text
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.inter(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                      color: Colors.white.withValues(alpha: 0.9),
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
                color: Colors.white.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.arrow_forward,
                color: Colors.white,
                size: 18,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
