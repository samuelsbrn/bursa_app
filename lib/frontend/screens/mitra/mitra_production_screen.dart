import "package:bursa_app/frontend/screens/common/contact_screen.dart";
import "package:bursa_app/frontend/screens/common/product_detail_screen.dart";
import "package:bursa_app/frontend/screens/common/action_form_screen.dart";
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:bursa_app/backend/services/app_crud_service.dart';
import 'package:bursa_app/frontend/theme/app_colors.dart';
import 'package:bursa_app/frontend/screens/mitra/mitra_dashboard.dart';

class MitraProductionScreen extends StatefulWidget {
  const MitraProductionScreen({super.key});

  @override
  State<MitraProductionScreen> createState() => _MitraProductionScreenState();
}

class _MitraProductionScreenState extends State<MitraProductionScreen> {
  int _activeToggle = 0; // 0 = Inventori, 1 = Pesanan Industri
  final AppCrudService _crud = AppCrudService.instance;

  @override
  Widget build(BuildContext context) {
    final isInventoryMode = _activeToggle == 0;
    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(250),
        child: Container(
          color: AppColors.mitraPrimaryBlue,
          padding: EdgeInsets.only(
            top: MediaQuery.of(context).padding.top + 16,
            left: 20,
            right: 20,
            bottom: 20,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Row(
                  children: [
                    const Icon(Icons.arrow_back, color: Colors.white, size: 18),
                    const SizedBox(width: 6),
                    Text(
                      'Kembali',
                      style: GoogleFonts.inter(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Kelola Produksi',
                style: GoogleFonts.inter(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Pantau status pemrosesan biomassa Anda',
                style: GoogleFonts.inter(
                  color: Colors.white.withValues(alpha: 0.85),
                  fontSize: 13,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Summary Stats
              ValueListenableBuilder<List<MitraInventoryItem>>(
                valueListenable: _crud.mitraInventory,
                builder: (context, inventory, _) {
                  final totalStock = inventory.fold<int>(
                    0,
                    (sum, item) => sum + item.stockKg,
                  );
                  return Container(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.03),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        _statItem(
                          'Stok Ready',
                          '$totalStock kg',
                          AppColors.mitraPrimaryBlueLight,
                        ),
                        Container(
                          width: 1,
                          height: 40,
                          color: AppColors.divider,
                        ),
                        _statItem(
                          'Batch Aktif',
                          '${inventory.length}',
                          AppColors.textPrimary,
                        ),
                        Container(
                          width: 1,
                          height: 40,
                          color: AppColors.divider,
                        ),
                        _statItem(
                          'Permintaan',
                          '2',
                          AppColors.mitraBannerPurple,
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 20),

              // Toggle
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    _toggleItem('Inventori', 0),
                    _toggleItem('Pesanan Industri', 1),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Tambah Produksi Baru Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    if (isInventoryMode) {
                      final values = await Navigator.push<Map<String, String>>(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ActionFormScreen(
                            title: 'Tambah Produksi',
                            description:
                                'Input batch produksi biomassa untuk inventori mitra.',
                            submitLabel: 'Simpan Produksi',
                            successMessage:
                                'Batch produksi baru berhasil ditambahkan.',
                            fields: [
                              'Nama Produk',
                              'Sumber Bahan Baku',
                              'Volume Produksi (kg)',
                              'Kualitas',
                              'Harga per kg',
                            ],
                          ),
                        ),
                      );
                      if (values != null) {
                        await _crud.createMitraInventory(
                          MitraInventoryItem(
                            id: _crud.nextId('inventory'),
                            title: _fallback(values['Nama Produk'], 'Biomassa'),
                            sourceMaterial: _fallback(
                              values['Sumber Bahan Baku'],
                              '-',
                            ),
                            stockKg: _toInt(values['Volume Produksi (kg)']),
                            quality: _fallback(values['Kualitas'], 'Standar'),
                            pricePerKg: _toInt(values['Harga per kg'], 3000),
                            status: 'Siap Jual',
                            createdAt: DateTime.now(),
                          ),
                        );
                      }
                      return;
                    }
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ActionFormScreen(
                          title: 'Buat Penawaran Industri',
                          description:
                              'Kirim penawaran harga dan kapasitas untuk kebutuhan industri.',
                          submitLabel: 'Kirim Penawaran',
                          successMessage: 'Penawaran berhasil dikirim.',
                          fields: [
                            'Nama Industri',
                            'Produk Ditawarkan',
                            'Volume (kg)',
                            'Harga per kg',
                          ],
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.add, size: 20),
                  label: Text(
                    isInventoryMode
                        ? 'Tambah Produksi Baru'
                        : 'Kirim Penawaran Baru',
                    style: GoogleFonts.inter(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.mitraPrimaryBlue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 28),

              // Stok Biomassa List
              Text(
                isInventoryMode ? 'Stok Biomassa' : 'Pesanan Industri',
                style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 16),
              _buildProductionSection(isInventoryMode),
            ],
          ),
        ),
      ),
      bottomNavigationBar: MitraBottomNav(
        currentIndex: 1,
        onTap: (index) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => MitraDashboard(initialIndex: index),
            ),
          );
        },
      ),
    );
  }

  Widget _statItem(String label, String value, Color valueColor) {
    return Expanded(
      child: Column(
        children: [
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 11,
              fontWeight: FontWeight.w400,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: valueColor,
            ),
          ),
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
          padding: const EdgeInsets.symmetric(vertical: 14),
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

  Widget _buildProductionSection(bool isInventoryMode) {
    if (isInventoryMode) {
      return ValueListenableBuilder<List<MitraInventoryItem>>(
        valueListenable: _crud.mitraInventory,
        builder: (context, items, _) {
          if (items.isEmpty) {
            return Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Text(
                'Belum ada batch inventori. Tambahkan produksi baru.',
                style: GoogleFonts.inter(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
            );
          }
          return Column(
            children: [
              for (int i = 0; i < items.length; i++) ...[
                _ProdukCard(
                  title: items[i].title,
                  asal: items[i].sourceMaterial,
                  stok: '${items[i].stockKg} kg',
                  kualitas: items[i].quality,
                  harga: _formatPrice(items[i].pricePerKg),
                  status: items[i].status,
                  onEdit: () => _editInventory(context, items[i]),
                  onDelete: () => _deleteInventory(context, items[i]),
                ),
                if (i != items.length - 1) const SizedBox(height: 16),
              ],
            ],
          );
        },
      );
    }

    return Column(
      children: const [
        _IndustryOrderCard(
          company: 'PT Pembangkit Jawa',
          request: 'Biochar Premium 3.000 kg',
          deadline: 'Tenggat: 12 Apr 2026',
          targetPrice: 'Target: Rp 4.000/kg',
          waNumber: '+62 811-2222-3333',
        ),
        SizedBox(height: 16),
        _IndustryOrderCard(
          company: 'Pabrik Tekstil Sentosa',
          request: 'Pellet Biomassa 2.000 kg',
          deadline: 'Tenggat: 18 Apr 2026',
          targetPrice: 'Target: Rp 3.200/kg',
          waNumber: '+62 811-7777-8888',
        ),
      ],
    );
  }

  Future<void> _editInventory(
    BuildContext context,
    MitraInventoryItem item,
  ) async {
    final values = await Navigator.push<Map<String, String>>(
      context,
      MaterialPageRoute(
        builder: (_) => ActionFormScreen(
          title: 'Ubah Produksi',
          description: 'Perbarui informasi batch produksi biomassa.',
          submitLabel: 'Simpan Perubahan',
          successMessage: 'Batch produksi diperbarui.',
          fields: const [
            'Nama Produk',
            'Sumber Bahan Baku',
            'Volume Produksi (kg)',
            'Kualitas',
            'Harga per kg',
          ],
          initialValues: {
            'Nama Produk': item.title,
            'Sumber Bahan Baku': item.sourceMaterial,
            'Volume Produksi (kg)': item.stockKg.toString(),
            'Kualitas': item.quality,
            'Harga per kg': item.pricePerKg.toString(),
          },
        ),
      ),
    );
    if (values == null) {
      return;
    }

    await _crud.updateMitraInventory(
      item.copyWith(
        title: _fallback(values['Nama Produk'], item.title),
        sourceMaterial: _fallback(
          values['Sumber Bahan Baku'],
          item.sourceMaterial,
        ),
        stockKg: _toInt(values['Volume Produksi (kg)'], item.stockKg),
        quality: _fallback(values['Kualitas'], item.quality),
        pricePerKg: _toInt(values['Harga per kg'], item.pricePerKg),
      ),
    );
  }

  Future<void> _deleteInventory(
    BuildContext context,
    MitraInventoryItem item,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            'Hapus Batch',
            style: GoogleFonts.inter(fontWeight: FontWeight.w700),
          ),
          content: Text(
            'Batch ${item.title} akan dihapus dari inventori.',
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
    await _crud.deleteMitraInventory(item.id);
    if (!context.mounted) {
      return;
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Batch inventori dihapus.')));
  }

  int _toInt(String? value, [int fallback = 0]) {
    final cleaned = (value ?? '').replaceAll(RegExp(r'[^0-9]'), '');
    if (cleaned.isEmpty) {
      return fallback;
    }
    return int.parse(cleaned);
  }

  String _fallback(String? value, String fallback) {
    final trimmed = (value ?? '').trim();
    if (trimmed.isEmpty) {
      return fallback;
    }
    return trimmed;
  }

  String _formatPrice(int value) {
    final digits = value.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      final indexFromEnd = digits.length - i;
      buffer.write(digits[i]);
      if (indexFromEnd > 1 && indexFromEnd % 3 == 1) {
        buffer.write('.');
      }
    }
    return buffer.toString();
  }
}

class _ProdukCard extends StatelessWidget {
  final String title, asal, stok, kualitas, harga, status;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const _ProdukCard({
    required this.title,
    required this.asal,
    required this.stok,
    required this.kualitas,
    required this.harga,
    required this.status,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 6),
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
                    fontWeight: FontWeight.w500,
                    color: AppColors.primaryGreen,
                  ),
                ),
              ),
              if (onEdit != null)
                IconButton(
                  tooltip: 'Ubah',
                  onPressed: onEdit,
                  icon: const Icon(
                    Icons.edit_outlined,
                    color: AppColors.mitraPrimaryBlue,
                  ),
                ),
              if (onDelete != null)
                IconButton(
                  tooltip: 'Hapus',
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Dari: $asal',
            style: GoogleFonts.inter(
              fontSize: 13,
              fontWeight: FontWeight.w400,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'Stok',
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          fontWeight: FontWeight.w400,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        stok,
                        style: GoogleFonts.inter(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F3FF),
                    borderRadius: BorderRadius.circular(10),
                  ), // Light purple bg
                  child: Column(
                    children: [
                      Text(
                        'Kualitas',
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          fontWeight: FontWeight.w400,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        kualitas,
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0FDF4),
                    borderRadius: BorderRadius.circular(10),
                  ), // Light green bg
                  child: Column(
                    children: [
                      Text(
                        'Harga/kg',
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          fontWeight: FontWeight.w400,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        harga,
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ContactScreen(
                          recipientName: 'Tim Procurement Industri',
                          role: 'Industri',
                          waNumber: '+62 811-2222-3333',
                        ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.mitraPrimaryBlue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(
                    'Jual ke Industri',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ProductDetailScreen(
                          title: title,
                          seller: 'PT Bio Energy',
                          price: 'Rp $harga',
                          stock: stok,
                          co2: '1.1t',
                          location: 'Gudang Mitra',
                          description:
                              'Produk hasil olahan mitra dengan kualitas $kualitas siap untuk pengadaan industri.',
                        ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.background,
                    foregroundColor: AppColors.textPrimary,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(
                    'Detail',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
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

class _IndustryOrderCard extends StatelessWidget {
  final String company;
  final String request;
  final String deadline;
  final String targetPrice;
  final String waNumber;

  const _IndustryOrderCard({
    required this.company,
    required this.request,
    required this.deadline,
    required this.targetPrice,
    required this.waNumber,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            company,
            style: GoogleFonts.inter(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            request,
            style: GoogleFonts.inter(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '$deadline • $targetPrice',
            style: GoogleFonts.inter(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ContactScreen(
                          recipientName: company,
                          role: 'Industri',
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
                    'Hubungi',
                    style: GoogleFonts.inter(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ActionFormScreen(
                          title: 'Kirim Penawaran',
                          description:
                              'Isi detail penawaran untuk menindaklanjuti permintaan industri.',
                          submitLabel: 'Kirim',
                          successMessage: 'Penawaran terkirim ke industri.',
                          fields: ['Nama Produk', 'Volume (kg)', 'Harga /kg'],
                        ),
                      ),
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.mitraPrimaryBlue,
                    side: const BorderSide(color: AppColors.mitraPrimaryBlue),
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
        ],
      ),
    );
  }
}
