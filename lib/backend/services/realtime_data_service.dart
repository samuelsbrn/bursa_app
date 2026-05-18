import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';

class RealtimeSupplyPoint {
  final String id;
  final String seller;
  final double lat;
  final double lng;
  final int stockKg;
  final int pricePerKg;
  final String waNumber;

  const RealtimeSupplyPoint({
    required this.id,
    required this.seller,
    required this.lat,
    required this.lng,
    required this.stockKg,
    required this.pricePerKg,
    required this.waNumber,
  });

  RealtimeSupplyPoint copyWith({int? stockKg, int? pricePerKg}) {
    return RealtimeSupplyPoint(
      id: id,
      seller: seller,
      lat: lat,
      lng: lng,
      stockKg: stockKg ?? this.stockKg,
      pricePerKg: pricePerKg ?? this.pricePerKg,
      waNumber: waNumber,
    );
  }
}

class RealtimeDataService {
  RealtimeDataService._();

  static final RealtimeDataService instance = RealtimeDataService._();
  final Random _random = Random();

  final ValueNotifier<DateTime> serverTime = ValueNotifier<DateTime>(
    DateTime.now(),
  );
  final ValueNotifier<Map<String, int>> prices =
      ValueNotifier<Map<String, int>>(<String, int>{
        'sekam_padi': 1600,
        'tongkol_jagung': 1500,
        'jerami_padi': 1200,
        'biochar': 3500,
        'pellet': 3200,
        'biochar_kayu': 4000,
      });
  final ValueNotifier<List<RealtimeSupplyPoint>> supplies =
      ValueNotifier<List<RealtimeSupplyPoint>>(const <RealtimeSupplyPoint>[
        RealtimeSupplyPoint(
          id: 'karawang',
          seller: 'Pak Budi Santoso',
          lat: -6.3000,
          lng: 107.3000,
          stockKg: 450,
          pricePerKg: 1600,
          waNumber: '+62 812-3456-7890',
        ),
        RealtimeSupplyPoint(
          id: 'subang',
          seller: 'Bu Siti Aminah',
          lat: -6.5000,
          lng: 107.7000,
          stockKg: 300,
          pricePerKg: 1500,
          waNumber: '+62 813-4567-8901',
        ),
        RealtimeSupplyPoint(
          id: 'purwakarta',
          seller: 'Pak Ahmad Yani',
          lat: -6.5500,
          lng: 107.4400,
          stockKg: 600,
          pricePerKg: 1800,
          waNumber: '+62 815-6789-0123',
        ),
      ]);

  Timer? _timer;

  void start() {
    if (_timer != null) {
      return;
    }
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      _updateRealtimeData();
    });
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  int getPrice(String key) => prices.value[key] ?? 0;

  String formatCurrency(int amount) {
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

  void _updateRealtimeData() {
    serverTime.value = DateTime.now();

    final nextPrices = <String, int>{};
    prices.value.forEach((key, value) {
      final delta = _random.nextInt(61) - 30;
      final updated = (value + delta).clamp(900, 6000);
      nextPrices[key] = updated;
    });
    prices.value = nextPrices;

    final updatedSupplies = supplies.value.map((item) {
      final stockDelta = _random.nextInt(41) - 20;
      final nextStock = (item.stockKg + stockDelta).clamp(80, 1500);
      final priceDelta = _random.nextInt(41) - 20;
      final nextPrice = (item.pricePerKg + priceDelta).clamp(1000, 3000);
      return item.copyWith(stockKg: nextStock, pricePerKg: nextPrice);
    }).toList();
    supplies.value = updatedSupplies;
  }
}
