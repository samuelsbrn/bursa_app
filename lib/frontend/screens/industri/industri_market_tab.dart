import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:bursa_app/backend/services/app_crud_service.dart';
import 'package:bursa_app/frontend/theme/app_colors.dart';
import 'package:bursa_app/frontend/screens/common/action_form_screen.dart';

class IndustriMarketTab extends StatefulWidget {
  const IndustriMarketTab({super.key});

  @override
  State<IndustriMarketTab> createState() => _IndustriMarketTabState();
}

class _IndustriMarketTabState extends State<IndustriMarketTab> {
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
                  'Kontrak & Pengadaan',
                  style: GoogleFonts.inter(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 18),
                _buildSearchBar(),
                const SizedBox(height: 24),
                _buildKontrakCard(context),
                const SizedBox(height: 24),
                ValueListenableBuilder<List<IndustriContract>>(
                  valueListenable: _crud.industriContracts,
                  builder: (context, contracts, _) {
                    return Text(
                      'Lelang Pengadaan Aktif (${contracts.length})',
                      style: GoogleFonts.inter(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    );
                  },
                ),
                const SizedBox(height: 14),
                _buildContractSection(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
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
                hintText: 'Cari kontrak atau mitra...',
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

  Widget _buildKontrakCard(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.industriPrimaryPurple,
            AppColors.industriLightPurple,
          ],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.handshake, color: Colors.white, size: 22),
              const SizedBox(width: 8),
              Text(
                'Kontrak Berjangka',
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            'Amankan pasokan biomassa untuk 6-12 bulan ke depan dengan harga tetap.',
            style: GoogleFonts.inter(
              fontSize: 13,
              fontWeight: FontWeight.w400,
              color: Colors.white.withValues(alpha: 0.85),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => _createContract(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppColors.industriPrimaryPurple,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              elevation: 0,
            ),
            child: Text(
              'Buat Kontrak Baru',
              style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContractSection() {
    return ValueListenableBuilder<List<IndustriContract>>(
      valueListenable: _crud.industriContracts,
      builder: (context, contracts, _) {
        if (contracts.isEmpty) {
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Text(
              'Belum ada kontrak. Tambahkan kontrak pengadaan baru.',
              style: GoogleFonts.inter(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
          );
        }

        return Column(
          children: [
            for (int i = 0; i < contracts.length; i++) ...[
              _LelangCard(
                title: contracts[i].name,
                deadline: '${contracts[i].durationMonths} bulan',
                penawar:
                    'Target ${_formatCurrency(contracts[i].targetPricePerKg)}/kg',
                status: contracts[i].status,
                onEdit: () => _editContract(context, contracts[i]),
                onDelete: () => _deleteContract(context, contracts[i]),
              ),
              if (i != contracts.length - 1) const SizedBox(height: 12),
            ],
          ],
        );
      },
    );
  }

  Future<void> _createContract(BuildContext context) async {
    final values = await Navigator.push<Map<String, String>>(
      context,
      MaterialPageRoute(
        builder: (_) => const ActionFormScreen(
          title: 'Buat Kontrak Baru',
          description:
              'Isi kebutuhan kontrak pengadaan biomassa jangka panjang.',
          submitLabel: 'Ajukan Kontrak',
          successMessage: 'Draft kontrak baru berhasil dibuat.',
          fields: [
            'Nama Kontrak',
            'Volume Kebutuhan (ton)',
            'Durasi (bulan)',
            'Harga Target /kg',
          ],
        ),
      ),
    );
    if (values == null) {
      return;
    }
    await _crud.createIndustriContract(
      IndustriContract(
        id: _crud.nextId('contract'),
        name: _fallback(values['Nama Kontrak'], 'Kontrak Pengadaan'),
        volumeTon: _toInt(values['Volume Kebutuhan (ton)'], 0),
        durationMonths: _toInt(values['Durasi (bulan)'], 1),
        targetPricePerKg: _toInt(values['Harga Target /kg'], 0),
        status: 'Terbuka',
        createdAt: DateTime.now(),
      ),
    );
  }

  Future<void> _editContract(
    BuildContext context,
    IndustriContract contract,
  ) async {
    final values = await Navigator.push<Map<String, String>>(
      context,
      MaterialPageRoute(
        builder: (_) => ActionFormScreen(
          title: 'Ubah Kontrak',
          description: 'Perbarui parameter kontrak pengadaan.',
          submitLabel: 'Simpan Perubahan',
          successMessage: 'Kontrak berhasil diperbarui.',
          fields: const [
            'Nama Kontrak',
            'Volume Kebutuhan (ton)',
            'Durasi (bulan)',
            'Harga Target /kg',
          ],
          initialValues: {
            'Nama Kontrak': contract.name,
            'Volume Kebutuhan (ton)': contract.volumeTon.toString(),
            'Durasi (bulan)': contract.durationMonths.toString(),
            'Harga Target /kg': contract.targetPricePerKg.toString(),
          },
        ),
      ),
    );
    if (values == null) {
      return;
    }
    await _crud.updateIndustriContract(
      contract.copyWith(
        name: _fallback(values['Nama Kontrak'], contract.name),
        volumeTon: _toInt(values['Volume Kebutuhan (ton)'], contract.volumeTon),
        durationMonths: _toInt(
          values['Durasi (bulan)'],
          contract.durationMonths,
        ),
        targetPricePerKg: _toInt(
          values['Harga Target /kg'],
          contract.targetPricePerKg,
        ),
      ),
    );
  }

  Future<void> _deleteContract(
    BuildContext context,
    IndustriContract contract,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            'Hapus Kontrak',
            style: GoogleFonts.inter(fontWeight: FontWeight.w700),
          ),
          content: Text(
            'Kontrak ${contract.name} akan dihapus.',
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
    await _crud.deleteIndustriContract(contract.id);
    if (!context.mounted) {
      return;
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Kontrak dihapus.')));
  }

  int _toInt(String? value, int fallback) {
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

  String _formatCurrency(int amount) {
    final digits = amount.toString();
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

class _LelangCard extends StatelessWidget {
  final String title;
  final String deadline;
  final String penawar;
  final String status;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _LelangCard({
    required this.title,
    required this.deadline,
    required this.penawar,
    required this.status,
    required this.onEdit,
    required this.onDelete,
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
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.industriVeryLightPurple,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  status,
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.industriPrimaryPurple,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Icon(
                Icons.event_outlined,
                size: 14,
                color: AppColors.textMuted,
              ),
              const SizedBox(width: 4),
              Text(
                'Durasi: $deadline',
                style: GoogleFonts.inter(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(width: 16),
              const Icon(
                Icons.price_check_outlined,
                size: 14,
                color: AppColors.textMuted,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  penawar,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton.icon(
                onPressed: onEdit,
                icon: const Icon(Icons.edit_outlined, size: 16),
                label: const Text('Ubah'),
              ),
              const SizedBox(width: 6),
              TextButton.icon(
                onPressed: onDelete,
                icon: const Icon(
                  Icons.delete_outline,
                  size: 16,
                  color: Colors.red,
                ),
                label: const Text('Hapus', style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
