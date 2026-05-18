import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:bursa_app/frontend/theme/app_colors.dart';

class WhyBursaSection extends StatelessWidget {
  const WhyBursaSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Mengapa BURSA?',
            style: GoogleFonts.inter(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 20),

          _WhyCard(
            icon: Icons.trending_up_rounded,
            iconColor: AppColors.primaryGreen,
            iconBgColor: AppColors.greenSurface,
            title: 'Pendapatan Tambahan',
            description:
                'Platform marketplace yang menghubungkan langsung petani dengan industri',
          ),
          const SizedBox(height: 14),

          _WhyCard(
            icon: Icons.recycling_rounded,
            iconColor: AppColors.mitraBlue,
            iconBgColor: const Color(0xFFEEEFFF),
            title: 'Ramah Lingkungan',
            description:
                'Kurangi emisi karbon dan berkontribusi untuk keberlanjutan lingkungan',
          ),
          const SizedBox(height: 14),

          _WhyCard(
            icon: Icons.hub_rounded,
            iconColor: AppColors.industriPurple,
            iconBgColor: const Color(0xFFF3EAFF),
            title: 'Ekosistem Terintegrasi',
            description: 'Rantai pasokan biomassa yang transparan dan terukur',
          ),
        ],
      ),
    );
  }
}

class _WhyCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBgColor;
  final String title;
  final String description;

  const _WhyCard({
    required this.icon,
    required this.iconColor,
    required this.iconBgColor,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border, width: 1),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowLight,
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icon
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: iconBgColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 24),
          ),
          const SizedBox(width: 14),

          // Text
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    color: AppColors.textSecondary,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
