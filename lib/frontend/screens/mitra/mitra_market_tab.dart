import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:bursa_app/backend/services/app_crud_service.dart';
import 'package:bursa_app/backend/services/realtime_data_service.dart';
import 'package:bursa_app/frontend/theme/app_colors.dart';
import 'package:bursa_app/frontend/screens/common/contact_screen.dart';
import 'package:bursa_app/frontend/screens/common/action_form_screen.dart';
import 'package:bursa_app/frontend/screens/common/checkout_screen.dart';
import 'package:bursa_app/frontend/screens/mitra/mitra_supply_map_screen.dart';

class MitraMarketTab extends StatefulWidget {
  const MitraMarketTab({super.key});

  @override
  State<MitraMarketTab> createState() => _MitraMarketTabState();
}

class _MitraMarketTabState extends State<MitraMarketTab> {
  int _activeToggle = 0; // 0 = Jual ke Industri, 1 = Cari Bahan Baku
  final RealtimeDataService _realtime = RealtimeDataService.instance;
  final AppCrudService _crud = AppCrudService.instance;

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
    final label = isSellMode ? '+ Tambah Produk Biomass' : '+ Cari Pasokan Terdekat';
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () async {
          if (isSellMode) {
            // === ALUR INTEGRASI: SIMPAN DATA BIOCHAR KE INDUSTRI MARKETPLACE ===
            final values = await Navigator.push<Map<String, String>>(
              context,
              MaterialPageRoute(
                builder: (_) => const ActionFormScreen(
                  title: 'Tambah Produk Biomass',
                  description: 'Masukkan data hasil olahan biomass untuk dijual ke Industri.',
                  submitLabel: 'Simpan Produk',
                  successMessage: 'Produk siap dibeli oleh Industri.',
                  fields: ['Nama Produk (Cth: Biochar)', 'Bahan Baku Asal', 'Stok (kg)', 'Harga per kg (Rp)'],
                ),
              ),
            );

            if (values != null) {
              await _crud.createMitraInventory(
                MitraInventoryItem(
                  id: _crud.nextId('inventory'),
                  title: (values['Nama Produk (Cth: Biochar)'] ?? 'Produk Biomass').trim(),
                  sourceMaterial: (values['Bahan Baku Asal'] ?? 'Residu').trim(),
                  stockKg: int.tryParse(values['Stok (kg)']?.replaceAll(RegExp(r'[^0-9]'), '') ?? '0') ?? 0,
                  quality: 'Premium',
                  pricePerKg: int.tryParse(values['Harga per kg (Rp)']?.replaceAll(RegExp(r'[^0-9]'), '') ?? '0') ?? 0,
                  status: 'Siap Jual',
                  createdAt: DateTime.now(),
                ),
              );
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Produk berhasil dipublikasikan di pasar Industri!')),
                );
              }
            }
          } else {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const MitraSupplyMapScreen()),
            );
          }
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

    return ValueListenableBuilder<List<FarmerListing>>(
      valueListenable: _crud.farmerListings,
      builder: (context, listings, _) {
        if (listings.isEmpty) {
          return Container(
            width: double.infinity, padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
            child: Text('Belum ada pasokan bahan baku dari petani saat ini.', style: GoogleFonts.inter(fontSize: 13, color: AppColors.textSecondary)),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Pasokan Bahan Baku (${listings.length})', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
            const SizedBox(height: 14),
            for (int i = 0; i < listings.length; i++) ...[
              _RawMaterialCard(listing: listings[i]),
              if (i != listings.length - 1) const SizedBox(height: 12),
            ],
          ],
        );
      },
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
  final FarmerListing listing;

  const _RawMaterialCard({required this.listing});

  String _formatCurrency(int amount) {
    final digits = amount.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      final indexFromEnd = digits.length - i;
      buffer.write(digits[i]);
      if (indexFromEnd > 1 && indexFromEnd % 3 == 1) buffer.write('.');
    }
    return 'Rp $buffer';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(listing.title, style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
          const SizedBox(height: 4),
          Text(listing.seller, style: GoogleFonts.inter(fontSize: 13, color: AppColors.textSecondary)),
          const SizedBox(height: 8),
          Text('${listing.weightKg} kg tersedia • ${listing.distanceKm <= 0 ? listing.location : "${listing.distanceKm.toStringAsFixed(1)} km"}', style: GoogleFonts.inter(fontSize: 12, color: AppColors.textSecondary)),
          const SizedBox(height: 2),
          Text('${_formatCurrency(listing.pricePerKg)}/kg', style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.mitraPrimaryBlue)),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => ContactScreen(recipientName: listing.seller, role: 'Petani', waNumber: listing.waNumber)));
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white, foregroundColor: AppColors.mitraPrimaryBlue,
                    side: const BorderSide(color: AppColors.mitraPrimaryBlue), elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: Text('Hubungi', style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => CheckoutScreen(
                      itemId: listing.id,
                      title: listing.title,
                      seller: listing.seller,
                      price: listing.pricePerKg,
                      availableStock: listing.weightKg,
                      productType: 'farmer',
                    )));
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.mitraPrimaryBlue, foregroundColor: Colors.white,
                    elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: Text('Beli', style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}