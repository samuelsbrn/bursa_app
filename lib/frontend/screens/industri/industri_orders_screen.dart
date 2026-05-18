import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:bursa_app/backend/services/app_crud_service.dart';
import 'package:bursa_app/frontend/theme/app_colors.dart';
import 'package:bursa_app/frontend/screens/common/contact_screen.dart';
import 'package:bursa_app/frontend/screens/common/order_tracking_screen.dart';
import 'package:bursa_app/frontend/screens/common/transaction_receipt.dart';
import 'package:bursa_app/frontend/screens/common/transaction_receipt_screen.dart';
import 'package:bursa_app/frontend/screens/industri/industri_dashboard.dart';

class IndustriOrdersScreen extends StatefulWidget {
  const IndustriOrdersScreen({super.key});

  @override
  State<IndustriOrdersScreen> createState() => _IndustriOrdersScreenState();
}

class _IndustriOrdersScreenState extends State<IndustriOrdersScreen> {
  int _activeToggle = 0; // 0 = Aktif, 1 = Selesai
  final AppCrudService _crud = AppCrudService.instance;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(250),
        child: Container(
          color: AppColors.industriPrimaryPurple,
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
                'Pesanan Saya',
                style: GoogleFonts.inter(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Kelola dan lacak semua pesanan biomassa Anda',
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
      body: ValueListenableBuilder<List<IndustriOrder>>(
        valueListenable: _crud.industriOrders,
        builder: (context, orders, _) {
          final activeOrders = orders
              .where((order) => order.status == IndustriOrderStatus.active)
              .toList();
          final completedOrders = orders
              .where((order) => order.status == IndustriOrderStatus.completed)
              .toList();

          final totalOrder = orders.length;
          final totalCo2 = orders.fold<double>(
            0,
            (sum, order) => sum + order.co2Ton,
          );
          final totalBiomassKg = orders.fold<int>(
            0,
            (sum, order) => sum + order.quantity,
          );
          final totalBelanja = orders.fold<int>(
            0,
            (sum, order) => sum + order.total,
          );

          final listToShow = _activeToggle == 0
              ? activeOrders
              : completedOrders;

          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _statBox(
                          'Total Pesanan',
                          '$totalOrder',
                          const Color(0xFFFAF5FF),
                          AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _statBox(
                          'Total CO2 Berkurang',
                          '${totalCo2.toStringAsFixed(1)} ton',
                          const Color(0xFFF0FDF4),
                          AppColors.esgGreenBg,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _statBox(
                          'Total Biomassa',
                          '${(totalBiomassKg / 1000).toStringAsFixed(1)}t',
                          const Color(0xFFEFF6FF),
                          const Color(0xFF2563EB),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _statBox(
                          'Total Belanja',
                          _shortMoney(totalBelanja),
                          const Color(0xFFFFF7ED),
                          const Color(0xFFEA580C),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        _toggleItem('Aktif (${activeOrders.length})', 0),
                        _toggleItem('Selesai (${completedOrders.length})', 1),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  _buildOrderSection(listToShow),
                ],
              ),
            ),
          );
        },
      ),
      bottomNavigationBar: IndustriBottomNav(
        currentIndex: 1,
        onTap: (index) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => IndustriDashboard(initialIndex: index),
            ),
          );
        },
      ),
    );
  }

  Widget _statBox(String label, String value, Color bgColor, Color textColor) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.black.withValues(alpha: 0.05)),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.inter(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: textColor,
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
            color: isActive
                ? AppColors.industriPrimaryPurple
                : Colors.transparent,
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

  Widget _buildOrderSection(List<IndustriOrder> listToShow) {
    if (listToShow.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Text(
          _activeToggle == 0
              ? 'Belum ada pesanan aktif.'
              : 'Belum ada pesanan selesai.',
          style: GoogleFonts.inter(
            fontSize: 13,
            color: AppColors.textSecondary,
          ),
        ),
      );
    }

    return Column(
      children: [
        for (int i = 0; i < listToShow.length; i++) ...[
          if (_activeToggle == 0)
            _ActiveOrderCard(
              order: listToShow[i],
              onComplete: () => _markOrderCompleted(listToShow[i]),
              onDelete: () => _deleteOrder(listToShow[i]),
            )
          else
            _CompletedOrderCard(
              order: listToShow[i],
              onDelete: () => _deleteOrder(listToShow[i]),
            ),
          if (i != listToShow.length - 1) const SizedBox(height: 12),
        ],
      ],
    );
  }

  Future<void> _markOrderCompleted(IndustriOrder order) async {
    await _crud.updateIndustriOrderStatus(
      order.id,
      IndustriOrderStatus.completed,
    );
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Pesanan dipindahkan ke status selesai.')),
    );
  }

  Future<void> _deleteOrder(IndustriOrder order) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            'Hapus Pesanan',
            style: GoogleFonts.inter(fontWeight: FontWeight.w700),
          ),
          content: Text(
            'Pesanan ${order.orderId} akan dihapus.',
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

    await _crud.deleteIndustriOrder(order.id);
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Pesanan dihapus.')));
  }

  String _shortMoney(int value) {
    final juta = value / 1000000;
    return '${juta.toStringAsFixed(1)}jt';
  }
}

class _ActiveOrderCard extends StatelessWidget {
  final IndustriOrder order;
  final VoidCallback onComplete;
  final VoidCallback onDelete;

  const _ActiveOrderCard({
    required this.order,
    required this.onComplete,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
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
              Text(
                order.orderId,
                style: GoogleFonts.inter(
                  fontSize: 11,
                  color: AppColors.textSecondary,
                ),
              ),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFDBEAFE),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Dalam Pengiriman',
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF2563EB),
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Selesaikan',
                    onPressed: onComplete,
                    icon: const Icon(Icons.check_circle_outline),
                  ),
                  IconButton(
                    tooltip: 'Hapus',
                    onPressed: onDelete,
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            order.title,
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            order.seller,
            style: GoogleFonts.inter(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _badgeInfo('Jumlah', '${order.quantity} kg')),
              const SizedBox(width: 8),
              Expanded(
                child: _badgeInfo(
                  'Total',
                  TransactionReceipt.formatCurrency(order.total),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _badgeInfo('CO2', '${order.co2Ton.toStringAsFixed(1)}t'),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            'Tracking: ${order.trackingNo}',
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
                        builder: (_) => OrderTrackingScreen(
                          orderId: order.orderId,
                          trackingNo: order.trackingNo,
                          title: order.title,
                          seller: order.seller,
                          estimatedArrival:
                              '${order.estimatedArrival.day}/${order.estimatedArrival.month}/${order.estimatedArrival.year}',
                        ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.industriPrimaryPurple,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(
                    'Lacak Pesanan',
                    style: GoogleFonts.inter(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ContactScreen(
                          recipientName: order.seller,
                          role: 'Mitra Pengolah',
                          waNumber: '+62 812-3456-7890',
                        ),
                      ),
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(
                    'Hubungi Mitra',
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

  Widget _badgeInfo(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: GoogleFonts.inter(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _CompletedOrderCard extends StatelessWidget {
  final IndustriOrder order;
  final VoidCallback onDelete;

  const _CompletedOrderCard({required this.order, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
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
              Text(
                order.orderId,
                style: GoogleFonts.inter(
                  fontSize: 11,
                  color: AppColors.textSecondary,
                ),
              ),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFD1FAE5),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Selesai',
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.esgGreenBg,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Hapus',
                    onPressed: onDelete,
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            order.title,
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            order.seller,
            style: GoogleFonts.inter(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Jumlah: ${order.quantity} kg • Total: ${TransactionReceipt.formatCurrency(order.total)}',
            style: GoogleFonts.inter(
              fontSize: 13,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Diterima: ${order.estimatedArrival.day}/${order.estimatedArrival.month}/${order.estimatedArrival.year}',
            style: GoogleFonts.inter(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    final receipt = TransactionReceipt(
                      transactionId: order.transactionId,
                      productTitle: order.title,
                      seller: order.seller,
                      paymentMethod: order.paymentMethod,
                      quantity: order.quantity,
                      unitPrice: order.unitPrice,
                      serviceFee: order.serviceFee,
                      shippingFee: order.shippingFee,
                      createdAt: order.orderedAt,
                    );
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            TransactionReceiptScreen(receipt: receipt),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.industriPrimaryPurple,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(
                    'Lihat Resi',
                    style: GoogleFonts.inter(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ContactScreen(
                          recipientName: order.seller,
                          role: 'Mitra Pengolah',
                          waNumber: '+62 812-3456-7890',
                        ),
                      ),
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(
                    'Hubungi Mitra',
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
