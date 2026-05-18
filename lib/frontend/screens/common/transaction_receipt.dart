class TransactionReceipt {
  final String transactionId;
  final String productTitle;
  final String seller;
  final String paymentMethod;
  final int quantity;
  final int unitPrice;
  final int serviceFee;
  final int shippingFee;
  final DateTime createdAt;

  const TransactionReceipt({
    required this.transactionId,
    required this.productTitle,
    required this.seller,
    required this.paymentMethod,
    required this.quantity,
    required this.unitPrice,
    required this.serviceFee,
    required this.shippingFee,
    required this.createdAt,
  });

  int get subtotal => unitPrice * quantity;

  int get total => subtotal + serviceFee + shippingFee;

  String get formattedDateTime {
    return '${_twoDigits(createdAt.day)}-${_twoDigits(createdAt.month)}-${createdAt.year} '
        '${_twoDigits(createdAt.hour)}:${_twoDigits(createdAt.minute)}';
  }

  static String formatCurrency(int amount) {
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

  String asTextReceipt() {
    return [
      'RESI TRANSAKSI BURSA',
      'ID Transaksi : $transactionId',
      'Waktu       : $formattedDateTime',
      'Produk      : $productTitle',
      'Penjual     : $seller',
      'Pembayaran  : $paymentMethod',
      'Qty         : $quantity',
      'Harga/unit  : ${formatCurrency(unitPrice)}',
      'Subtotal    : ${formatCurrency(subtotal)}',
      'Biaya Layanan: ${formatCurrency(serviceFee)}',
      'Pengiriman  : ${formatCurrency(shippingFee)}',
      'TOTAL       : ${formatCurrency(total)}',
    ].join('\n');
  }

  static int parseCurrencyToInt(String value) {
    final digitsOnly = value.replaceAll(RegExp(r'[^0-9]'), '');
    if (digitsOnly.isEmpty) {
      return 0;
    }
    return int.parse(digitsOnly);
  }

  String _twoDigits(int value) => value.toString().padLeft(2, '0');
}
