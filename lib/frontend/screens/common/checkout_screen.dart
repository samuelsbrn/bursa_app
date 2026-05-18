import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:bursa_app/backend/models/app_user.dart';
import 'package:bursa_app/backend/services/app_crud_service.dart';
import 'package:bursa_app/backend/services/session_service.dart';
import 'package:bursa_app/frontend/theme/app_colors.dart';
import 'package:bursa_app/frontend/screens/common/success_screen.dart';
import 'package:bursa_app/frontend/screens/common/transaction_receipt.dart';

class CheckoutScreen extends StatefulWidget {
  final String title;
  final String seller;
  final String price;

  const CheckoutScreen({
    super.key,
    required this.title,
    required this.seller,
    required this.price,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  static const int _quantity = 1;
  static const int _serviceFee = 2500;
  static const int _shippingFee = 15000;

  String _selectedPaymentMethod = 'Transfer Bank (VA)';

  int get _unitPrice => TransactionReceipt.parseCurrencyToInt(widget.price);

  int get _subtotal => _unitPrice * _quantity;

  int get _total => _subtotal + _serviceFee + _shippingFee;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'Checkout',
          style: GoogleFonts.inter(fontWeight: FontWeight.w700),
        ),
        backgroundColor: Colors.white,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle('Ringkasan Pesanan'),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: AppColors.industriVeryLightPurple,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.eco_rounded,
                      color: AppColors.industriPrimaryPurple,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.title,
                          style: GoogleFonts.inter(
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.seller,
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '$_quantity unit',
                    style: GoogleFonts.inter(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            _buildSectionTitle('Metode Pembayaran'),
            const SizedBox(height: 16),
            _paymentOption(
              'Transfer Bank (VA)',
              Icons.account_balance_outlined,
            ),
            const SizedBox(height: 12),
            _paymentOption('E-Wallet', Icons.account_balance_wallet_outlined),
            const SizedBox(height: 32),
            _buildSectionTitle('Rincian Biaya'),
            const SizedBox(height: 16),
            _priceRow('Harga Satuan', _formatCurrency(_unitPrice)),
            const SizedBox(height: 12),
            _priceRow('Subtotal', _formatCurrency(_subtotal)),
            const SizedBox(height: 12),
            _priceRow('Biaya Layanan', _formatCurrency(_serviceFee)),
            const SizedBox(height: 12),
            _priceRow('Biaya Pengiriman', _formatCurrency(_shippingFee)),
            const Divider(height: 32),
            _priceRow(
              'Total Pembayaran',
              _formatCurrency(_total),
              isTotal: true,
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: ElevatedButton(
          onPressed: _payNow,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.industriPrimaryPurple,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 0,
          ),
          child: Text(
            'Bayar Sekarang',
            style: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 16),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: GoogleFonts.inter(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
      ),
    );
  }

  Widget _paymentOption(String label, IconData icon) {
    final bool isSelected = label == _selectedPaymentMethod;
    return InkWell(
      onTap: () => setState(() => _selectedPaymentMethod = label),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? AppColors.industriPrimaryPurple
                : AppColors.border,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected
                  ? AppColors.industriPrimaryPurple
                  : AppColors.textSecondary,
            ),
            const SizedBox(width: 16),
            Text(
              label,
              style: GoogleFonts.inter(
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
            const Spacer(),
            if (isSelected)
              const Icon(
                Icons.check_circle_rounded,
                color: AppColors.industriPrimaryPurple,
              ),
          ],
        ),
      ),
    );
  }

  Widget _priceRow(String label, String value, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: isTotal ? 16 : 14,
            fontWeight: isTotal ? FontWeight.w700 : FontWeight.w400,
            color: isTotal ? AppColors.textPrimary : AppColors.textSecondary,
          ),
        ),
        Text(
          value,
          style: GoogleFonts.inter(
            fontSize: isTotal ? 20 : 14,
            fontWeight: isTotal ? FontWeight.w800 : FontWeight.w600,
            color: isTotal
                ? AppColors.industriPrimaryPurple
                : AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  String _formatCurrency(int amount) {
    return TransactionReceipt.formatCurrency(amount);
  }

  Future<void> _payNow() async {
    final now = DateTime.now();
    final String serial = now.microsecondsSinceEpoch.toString().substring(7);
    final receipt = TransactionReceipt(
      transactionId: 'TRX-$serial',
      productTitle: widget.title,
      seller: widget.seller,
      paymentMethod: _selectedPaymentMethod,
      quantity: _quantity,
      unitPrice: _unitPrice,
      serviceFee: _serviceFee,
      shippingFee: _shippingFee,
      createdAt: now,
    );
    final activeRole = SessionService.instance.user?.role;
    if (activeRole == AppRole.industri) {
      final service = AppCrudService.instance;
      final order = IndustriOrder(
        id: service.nextId('order'),
        orderId: service.nextOrderDisplayId(),
        transactionId: receipt.transactionId,
        title: widget.title,
        seller: widget.seller,
        quantity: _quantity,
        unitPrice: _unitPrice,
        serviceFee: _serviceFee,
        shippingFee: _shippingFee,
        co2Ton: (_quantity * 1.2),
        orderedAt: now,
        estimatedArrival: now.add(const Duration(days: 5)),
        trackingNo: service.nextTrackingNo(),
        paymentMethod: _selectedPaymentMethod,
        status: IndustriOrderStatus.active,
      );
      await service.createIndustriOrder(order);
    }

    if (!mounted) {
      return;
    }
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => SuccessScreen(receipt: receipt)),
    );
  }
}
