import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:bursa_app/backend/services/realtime_data_service.dart';
import 'package:bursa_app/frontend/theme/app_colors.dart';
import 'package:bursa_app/frontend/screens/common/contact_screen.dart';
import 'package:bursa_app/frontend/screens/mitra/mitra_production_screen.dart';
import 'package:bursa_app/frontend/screens/mitra/mitra_supply_map_screen.dart';

class MitraMarketTab extends StatefulWidget {
  const MitraMarketTab({super.key});

  @override
  State<MitraMarketTab> createState() => _MitraMarketTabState();
}

class _MitraMarketTabState extends State<MitraMarketTab> {
  int _activeToggle = 0; // 0 = Jual ke Industri, 1 = Cari Bahan Baku
  final RealtimeDataService _realtime = RealtimeDataService.instance;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                Text(
                  'Pasar B2B',
                  style: GoogleFonts.inter(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                ValueListenableBuilder<DateTime>(
                  valueListenable: _realtime.serverTime,
                  builder: (context, value, _) {
                    final hh = value.hour.toString().padLeft(2, '0');
                    final mm = value.minute.toString().padLeft(2, '0');
                    final ss = value.second.toString().padLeft(2, '0');
                    return Text(
                      'Data real-time • $hh:$mm:$ss',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    );
                  },
                ),
                const SizedBox(height: 18),
                _buildToggle(),
                const SizedBox(height: 16),
                _buildSearchBar(),
                const SizedBox(height: 18),
                _buildPermintaanCard(),
                const SizedBox(height: 16),
                _buildTawarkanBtn(),
                const SizedBox(height: 24),
                _buildMarketSection(),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildToggle() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          _toggleItem('Jual ke Industri', 0),
          _toggleItem('Cari Bahan Baku', 1),
        ],
      ),
    );
  }

  Widget _toggleItem(String label, int index) {
    final isActive = _activeToggle == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _activeToggle = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isActive ? AppColors.mitraPrimaryBlue : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: isActive ? Colors.white : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    final hint = _activeToggle == 0
        ? 'Cari perusahaan atau kebutuhan...'
        : 'Cari lokasi petani atau jenis bahan baku...';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          const Icon(Icons.search, color: AppColors.textMuted, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: GoogleFonts.inter(
                  fontSize: 14,
                  color: AppColors.textMuted,
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
          Container(width: 1, height: 24, color: AppColors.divider),
          const SizedBox(width: 10),
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: AppColors.mitraPrimaryBlue,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.tune, color: Colors.white, size: 18),
          ),
        ],
      ),
    );
  }

  Widget _buildPermintaanCard() {
    final title = _activeToggle == 0
        ? 'Tren Kebutuhan Industri'
        : 'Tren Harga Bahan Baku';
    return ValueListenableBuilder<Map<String, int>>(
      valueListenable: _realtime.prices,
      builder: (context, prices, child) {
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.mitraBannerPurple, Color(0xFF6D28D9)],
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.business, color: Colors.white, size: 18),
                  const SizedBox(width: 6),
                  Text(
                    title,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  _trenItem(
                    _activeToggle == 0 ? 'Biochar' : 'Sekam Padi',
                    _realtime.formatCurrency(
                      _activeToggle == 0
                          ? _realtime.getPrice('biochar')
                          : _realtime.getPrice('sekam_padi'),
                    ),
                  ),
                  _trenItem(
                    _activeToggle == 0 ? 'Wood Pellet' : 'Tongkol Jagung',
                    _realtime.formatCurrency(
                      _activeToggle == 0
                          ? _realtime.getPrice('pellet')
                          : _realtime.getPrice('tongkol_jagung'),
                    ),
                  ),
                  _trenItem(
                    _activeToggle == 0 ? 'Briket' : 'Sisa Kayu',
                    _realtime.formatCurrency(
                      _activeToggle == 0
                          ? _realtime.getPrice('jerami_padi')
                          : _realtime.getPrice('biochar_kayu'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _trenItem(String label, String growth) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 11,
              fontWeight: FontWeight.w400,
              color: Colors.white.withValues(alpha: 0.8),
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(Icons.sync, color: Colors.white, size: 12),
              const SizedBox(width: 2),
              Text(
                growth,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTawarkanBtn() {
    final isSellMode = _activeToggle == 0;
    final label = isSellMode ? '+ Tawarkan Produk' : '+ Cari Pasokan Terdekat';
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => isSellMode
                  ? const MitraProductionScreen()
                  : const MitraSupplyMapScreen(),
            ),
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.mitraPrimaryBlue,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 0,
        ),
        child: Text(
          label,
          style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Widget _buildMarketSection() {
    if (_activeToggle == 0) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Text(
            'Permintaan Aktif (3)',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: 14),
          _IndustryRequestCard(
            title: 'Biochar Premium',
            company: 'PT Pembangkit Jawa',
            volume: '5.000 kg',
            deadline: '15 Apr 2026',
            hargaPerKg: 'Rp 4.000',
            status: 'Tinggi',
          ),
          SizedBox(height: 12),
          _IndustryRequestCard(
            title: 'Biomass Pellet',
            company: 'Pabrik Tekstil Sentosa',
            volume: '2.000 kg',
            deadline: '20 Apr 2026',
            hargaPerKg: 'Rp 3.000',
            status: 'Normal',
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: const [
        Text(
          'Pasokan Bahan Baku (3)',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        SizedBox(height: 14),
        _RawMaterialCard(
          product: 'Sekam Padi',
          farmer: 'Pak Budi Santoso',
          volume: '900 kg tersedia',
          distance: 'Karawang • 3.2 km',
          pricePerKg: 'Rp 1.650/kg',
          waNumber: '+62 812-3344-5566',
        ),
        SizedBox(height: 12),
        _RawMaterialCard(
          product: 'Tongkol Jagung',
          farmer: 'Bu Siti Aminah',
          volume: '700 kg tersedia',
          distance: 'Subang • 8.5 km',
          pricePerKg: 'Rp 1.550/kg',
          waNumber: '+62 813-4455-6677',
        ),
      ],
    );
  }
}

class _IndustryRequestCard extends StatelessWidget {
  final String title, company, volume, deadline, hargaPerKg, status;
  const _IndustryRequestCard({
    required this.title,
    required this.company,
    required this.volume,
    required this.deadline,
    required this.hargaPerKg,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.badgeYellowBg,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  status,
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.badgeYellowText,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            company,
            style: GoogleFonts.inter(
              fontSize: 13,
              fontWeight: FontWeight.w400,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(
                Icons.inventory_2_outlined,
                size: 14,
                color: AppColors.textMuted,
              ),
              const SizedBox(width: 4),
              Text(
                volume,
                style: GoogleFonts.inter(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(width: 16),
              const Icon(
                Icons.event_outlined,
                size: 14,
                color: AppColors.textMuted,
              ),
              const SizedBox(width: 4),
              Text(
                'Tenggat: $deadline',
                style: GoogleFonts.inter(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(color: AppColors.divider, height: 1),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Penawaran Maks',
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      fontWeight: FontWeight.w400,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    hargaPerKg,
                    style: GoogleFonts.inter(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppColors.mitraPrimaryBlue,
                    ),
                  ),
                ],
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ContactScreen(
                        recipientName: company,
                        role: 'Industri',
                        waNumber: '+62 811-2222-3333',
                      ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.mitraPrimaryBlue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 10,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  'Tawarkan',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RawMaterialCard extends StatelessWidget {
  final String product;
  final String farmer;
  final String volume;
  final String distance;
  final String pricePerKg;
  final String waNumber;

  const _RawMaterialCard({
    required this.product,
    required this.farmer,
    required this.volume,
    required this.distance,
    required this.pricePerKg,
    required this.waNumber,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            product,
            style: GoogleFonts.inter(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            farmer,
            style: GoogleFonts.inter(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '$volume • $distance',
            style: GoogleFonts.inter(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            pricePerKg,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.mitraPrimaryBlue,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ContactScreen(
                      recipientName: farmer,
                      role: 'Petani',
                      waNumber: waNumber,
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.mitraPrimaryBlue,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(
                'Hubungi Petani',
                style: GoogleFonts.inter(fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
