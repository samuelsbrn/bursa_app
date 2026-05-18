import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:bursa_app/backend/services/app_crud_service.dart';
import 'package:bursa_app/backend/services/realtime_data_service.dart';
import 'package:bursa_app/backend/services/session_service.dart';
import 'package:bursa_app/frontend/theme/app_colors.dart';
import 'package:bursa_app/frontend/screens/common/action_form_screen.dart';
import 'package:bursa_app/frontend/screens/common/contact_screen.dart';

class FarmerMarketTab extends StatefulWidget {
  const FarmerMarketTab({super.key});

  @override
  State<FarmerMarketTab> createState() => _FarmerMarketTabState();
}

class _FarmerMarketTabState extends State<FarmerMarketTab> {
  int _activeToggle = 0; // 0 = Jual Residu, 1 = Cari Mitra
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
                  'Pasar Residu Pertanian',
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
                _buildHargaCard(),
                const SizedBox(height: 16),
                _buildBuatListingBtn(),
                const SizedBox(height: 24),
                _buildListingSection(),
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
        children: [_toggleItem('Jual Residu', 0), _toggleItem('Cari Mitra', 1)],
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
            color: isActive ? AppColors.primaryGreen : Colors.transparent,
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
        ? 'Cari jenis residu...'
        : 'Cari mitra atau kebutuhan...';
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
              color: AppColors.primaryGreen,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.tune, color: Colors.white, size: 18),
          ),
        ],
      ),
    );
  }

  Widget _buildHargaCard() {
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
              colors: [Color(0xFF28A745), Color(0xFF1E8F38)],
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.trending_up, color: Colors.white, size: 18),
                  const SizedBox(width: 6),
                  Text(
                    'Harga Rata-rata Hari Ini',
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
                  _hargaItem(
                    'Sekam Padi',
                    '${_realtime.formatCurrency(_realtime.getPrice('sekam_padi'))}/kg',
                  ),
                  _hargaItem(
                    'Tongkol Jagung',
                    '${_realtime.formatCurrency(_realtime.getPrice('tongkol_jagung'))}/kg',
                  ),
                  _hargaItem(
                    'Jerami Padi',
                    '${_realtime.formatCurrency(_realtime.getPrice('jerami_padi'))}/kg',
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _hargaItem(String label, String price) {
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
          Text(
            price,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBuatListingBtn() {
    final isSellMode = _activeToggle == 0;
    final label = isSellMode
        ? '+ Buat Listing Residu'
        : '+ Hubungi Mitra Cepat';
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () async {
          if (isSellMode) {
            final values = await Navigator.push<Map<String, String>>(
              context,
              MaterialPageRoute(
                builder: (_) => const ActionFormScreen(
                  title: 'Buat Listing Baru',
                  description:
                      'Masukkan data residu pertanian untuk dipublikasikan ke mitra pengolah.',
                  submitLabel: 'Simpan Listing',
                  successMessage: 'Listing baru berhasil disimpan.',
                  fields: [
                    'Jenis Residu',
                    'Berat (kg)',
                    'Lokasi',
                    'Harga per kg',
                  ],
                ),
              ),
            );
            if (values == null) {
              return;
            }
            await _crud.createFarmerListing(
              FarmerListing(
                id: _crud.nextId('listing'),
                title: values['Jenis Residu']?.trim().isEmpty ?? true
                    ? 'Residu Pertanian'
                    : values['Jenis Residu']!.trim(),
                seller: _myName(),
                weightKg: _toInt(values['Berat (kg)']),
                location: (values['Lokasi'] ?? 'Lokasi tidak diketahui').trim(),
                distanceKm: 0.0,
                pricePerKg: _toInt(values['Harga per kg']),
                status: 'Tersedia',
                waNumber: SessionService.instance.user?.waNumber ?? '-',
                createdAt: DateTime.now(),
              ),
            );
            return;
          }
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const ContactScreen(
                recipientName: 'Tim Kemitraan BURSA',
                role: 'Mitra Support',
                waNumber: '+62 811-3333-4444',
              ),
            ),
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryGreen,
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

  Widget _buildListingSection() {
    if (_activeToggle == 0) {
      return ValueListenableBuilder<List<FarmerListing>>(
        valueListenable: _crud.farmerListings,
        builder: (context, listings, _) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Listing Residu (${listings.length})',
                style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 14),
              if (listings.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Text(
                    'Belum ada listing. Tambahkan listing baru.',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              for (int i = 0; i < listings.length; i++) ...[
                _MarketListingCard(
                  title: listings[i].title,
                  seller: listings[i].seller,
                  weight: '${listings[i].weightKg} kg',
                  distance: listings[i].distanceKm <= 0
                      ? listings[i].location
                      : '${listings[i].distanceKm.toStringAsFixed(1)} km',
                  hargaPerKg: _formatIntCurrency(listings[i].pricePerKg),
                  status: listings[i].status,
                  waNumber: listings[i].waNumber,
                  onEdit: () => _editListing(context, listings[i]),
                  onDelete: () => _deleteListing(context, listings[i]),
                ),
                if (i != listings.length - 1) const SizedBox(height: 12),
              ],
            ],
          );
        },
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: const [
        Text(
          'Permintaan Mitra (2)',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        SizedBox(height: 14),
        _MitraRequestCard(
          mitra: 'UD Biomassa Jaya',
          need: 'Sekam Padi 1.200 kg',
          budget: 'Rp 1.700/kg',
          deadline: 'Tenggat: 24 jam',
          waNumber: '+62 812-7788-9900',
        ),
        SizedBox(height: 12),
        _MitraRequestCard(
          mitra: 'PT Bio Energy',
          need: 'Tongkol Jagung 900 kg',
          budget: 'Rp 1.550/kg',
          deadline: 'Tenggat: 2 hari',
          waNumber: '+62 813-6655-4400',
        ),
      ],
    );
  }

  Future<void> _editListing(BuildContext context, FarmerListing listing) async {
    final values = await Navigator.push<Map<String, String>>(
      context,
      MaterialPageRoute(
        builder: (_) => ActionFormScreen(
          title: 'Ubah Listing',
          description: 'Perbarui data listing residu.',
          submitLabel: 'Simpan Perubahan',
          successMessage: 'Listing berhasil diperbarui.',
          fields: const [
            'Jenis Residu',
            'Berat (kg)',
            'Lokasi',
            'Harga per kg',
          ],
          initialValues: {
            'Jenis Residu': listing.title,
            'Berat (kg)': listing.weightKg.toString(),
            'Lokasi': listing.location,
            'Harga per kg': listing.pricePerKg.toString(),
          },
        ),
      ),
    );
    if (values == null) {
      return;
    }

    await _crud.updateFarmerListing(
      listing.copyWith(
        title: values['Jenis Residu']?.trim().isEmpty ?? true
            ? listing.title
            : values['Jenis Residu']!.trim(),
        weightKg: _toInt(values['Berat (kg)']),
        location: (values['Lokasi'] ?? listing.location).trim(),
        pricePerKg: _toInt(values['Harga per kg']),
      ),
    );
  }

  Future<void> _deleteListing(
    BuildContext context,
    FarmerListing listing,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            'Hapus Listing',
            style: GoogleFonts.inter(fontWeight: FontWeight.w700),
          ),
          content: Text(
            'Listing ${listing.title} akan dihapus.',
            style: GoogleFonts.inter(fontSize: 13),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );
    if (confirmed != true) {
      return;
    }
    await _crud.deleteFarmerListing(listing.id);
    if (!context.mounted) {
      return;
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Listing dihapus.')));
  }

  String _myName() {
    return SessionService.instance.user?.fullName ?? 'Pengguna';
  }

  int _toInt(String? value) {
    final cleaned = (value ?? '').replaceAll(RegExp(r'[^0-9]'), '');
    if (cleaned.isEmpty) {
      return 0;
    }
    return int.parse(cleaned);
  }

  String _formatIntCurrency(int value) {
    final digits = value.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      final indexFromEnd = digits.length - i;
      buffer.write(digits[i]);
      if (indexFromEnd > 1 && indexFromEnd % 3 == 1) {
        buffer.write('.');
      }
    }
    return 'Rp $buffer';
  }
}

// ─── Market Listing Card ─────────────────────────────────────────────

class _MarketListingCard extends StatelessWidget {
  final String title, seller, weight, distance, hargaPerKg, status, waNumber;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  const _MarketListingCard({
    required this.title,
    required this.seller,
    required this.weight,
    required this.distance,
    required this.hargaPerKg,
    required this.status,
    required this.waNumber,
    this.onEdit,
    this.onDelete,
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
                  color: AppColors.badgeGreenBg,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  status,
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryGreen,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            seller,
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
                Icons.scale_outlined,
                size: 14,
                color: AppColors.textMuted,
              ),
              const SizedBox(width: 4),
              Text(
                weight,
                style: GoogleFonts.inter(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(width: 16),
              const Icon(
                Icons.location_on_outlined,
                size: 14,
                color: AppColors.textMuted,
              ),
              const SizedBox(width: 4),
              Text(
                distance,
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
                    'Harga per kg',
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
                      color: AppColors.primaryGreen,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  if (onEdit != null)
                    IconButton(
                      tooltip: 'Ubah',
                      onPressed: onEdit,
                      icon: const Icon(
                        Icons.edit_outlined,
                        color: AppColors.primaryGreen,
                      ),
                    ),
                  if (onDelete != null)
                    IconButton(
                      tooltip: 'Hapus',
                      onPressed: onDelete,
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                    ),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ContactScreen(
                            recipientName: seller,
                            role: 'Petani',
                            waNumber: waNumber,
                          ),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryGreen,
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
                      'Hubungi',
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
        ],
      ),
    );
  }
}

class _MitraRequestCard extends StatelessWidget {
  final String mitra;
  final String need;
  final String budget;
  final String deadline;
  final String waNumber;

  const _MitraRequestCard({
    required this.mitra,
    required this.need,
    required this.budget,
    required this.deadline,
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
            mitra,
            style: GoogleFonts.inter(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            need,
            style: GoogleFonts.inter(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '$budget • $deadline',
            style: GoogleFonts.inter(
              fontSize: 12,
              color: AppColors.textSecondary,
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
                      recipientName: mitra,
                      role: 'Mitra Pengolah',
                      waNumber: waNumber,
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryGreen,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(
                'Tawarkan',
                style: GoogleFonts.inter(fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
