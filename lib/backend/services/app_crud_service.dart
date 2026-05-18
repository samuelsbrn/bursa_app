import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum IndustriOrderStatus { active, completed }

String industriOrderStatusToStorage(IndustriOrderStatus status) {
  switch (status) {
    case IndustriOrderStatus.active:
      return 'active';
    case IndustriOrderStatus.completed:
      return 'completed';
  }
}

IndustriOrderStatus industriOrderStatusFromStorage(String value) {
  switch (value) {
    case 'completed':
      return IndustriOrderStatus.completed;
    case 'active':
    default:
      return IndustriOrderStatus.active;
  }
}

class FarmerListing {
  final String id;
  final String title;
  final String seller;
  final int weightKg;
  final String location;
  final double distanceKm;
  final int pricePerKg;
  final String status;
  final String waNumber;
  final DateTime createdAt;

  const FarmerListing({
    required this.id,
    required this.title,
    required this.seller,
    required this.weightKg,
    required this.location,
    required this.distanceKm,
    required this.pricePerKg,
    required this.status,
    required this.waNumber,
    required this.createdAt,
  });

  FarmerListing copyWith({
    String? title,
    String? seller,
    int? weightKg,
    String? location,
    double? distanceKm,
    int? pricePerKg,
    String? status,
    String? waNumber,
  }) {
    return FarmerListing(
      id: id,
      title: title ?? this.title,
      seller: seller ?? this.seller,
      weightKg: weightKg ?? this.weightKg,
      location: location ?? this.location,
      distanceKm: distanceKm ?? this.distanceKm,
      pricePerKg: pricePerKg ?? this.pricePerKg,
      status: status ?? this.status,
      waNumber: waNumber ?? this.waNumber,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'seller': seller,
      'weightKg': weightKg,
      'location': location,
      'distanceKm': distanceKm,
      'pricePerKg': pricePerKg,
      'status': status,
      'waNumber': waNumber,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory FarmerListing.fromJson(Map<String, dynamic> json) {
    return FarmerListing(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      seller: json['seller'] as String? ?? '',
      weightKg: (json['weightKg'] as num?)?.toInt() ?? 0,
      location: json['location'] as String? ?? '',
      distanceKm: (json['distanceKm'] as num?)?.toDouble() ?? 0,
      pricePerKg: (json['pricePerKg'] as num?)?.toInt() ?? 0,
      status: json['status'] as String? ?? 'Tersedia',
      waNumber: json['waNumber'] as String? ?? '',
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}

class MitraInventoryItem {
  final String id;
  final String title;
  final String sourceMaterial;
  final int stockKg;
  final String quality;
  final int pricePerKg;
  final String status;
  final DateTime createdAt;

  const MitraInventoryItem({
    required this.id,
    required this.title,
    required this.sourceMaterial,
    required this.stockKg,
    required this.quality,
    required this.pricePerKg,
    required this.status,
    required this.createdAt,
  });

  MitraInventoryItem copyWith({
    String? title,
    String? sourceMaterial,
    int? stockKg,
    String? quality,
    int? pricePerKg,
    String? status,
  }) {
    return MitraInventoryItem(
      id: id,
      title: title ?? this.title,
      sourceMaterial: sourceMaterial ?? this.sourceMaterial,
      stockKg: stockKg ?? this.stockKg,
      quality: quality ?? this.quality,
      pricePerKg: pricePerKg ?? this.pricePerKg,
      status: status ?? this.status,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'sourceMaterial': sourceMaterial,
      'stockKg': stockKg,
      'quality': quality,
      'pricePerKg': pricePerKg,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory MitraInventoryItem.fromJson(Map<String, dynamic> json) {
    return MitraInventoryItem(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      sourceMaterial: json['sourceMaterial'] as String? ?? '',
      stockKg: (json['stockKg'] as num?)?.toInt() ?? 0,
      quality: json['quality'] as String? ?? '',
      pricePerKg: (json['pricePerKg'] as num?)?.toInt() ?? 0,
      status: json['status'] as String? ?? 'Siap Jual',
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}

class IndustriContract {
  final String id;
  final String name;
  final int volumeTon;
  final int durationMonths;
  final int targetPricePerKg;
  final String status;
  final DateTime createdAt;

  const IndustriContract({
    required this.id,
    required this.name,
    required this.volumeTon,
    required this.durationMonths,
    required this.targetPricePerKg,
    required this.status,
    required this.createdAt,
  });

  IndustriContract copyWith({
    String? name,
    int? volumeTon,
    int? durationMonths,
    int? targetPricePerKg,
    String? status,
  }) {
    return IndustriContract(
      id: id,
      name: name ?? this.name,
      volumeTon: volumeTon ?? this.volumeTon,
      durationMonths: durationMonths ?? this.durationMonths,
      targetPricePerKg: targetPricePerKg ?? this.targetPricePerKg,
      status: status ?? this.status,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'volumeTon': volumeTon,
      'durationMonths': durationMonths,
      'targetPricePerKg': targetPricePerKg,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory IndustriContract.fromJson(Map<String, dynamic> json) {
    return IndustriContract(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      volumeTon: (json['volumeTon'] as num?)?.toInt() ?? 0,
      durationMonths: (json['durationMonths'] as num?)?.toInt() ?? 0,
      targetPricePerKg: (json['targetPricePerKg'] as num?)?.toInt() ?? 0,
      status: json['status'] as String? ?? 'Terbuka',
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}

class IndustriOrder {
  final String id;
  final String orderId;
  final String transactionId;
  final String title;
  final String seller;
  final int quantity;
  final int unitPrice;
  final int serviceFee;
  final int shippingFee;
  final double co2Ton;
  final DateTime orderedAt;
  final DateTime estimatedArrival;
  final String trackingNo;
  final String paymentMethod;
  final IndustriOrderStatus status;

  const IndustriOrder({
    required this.id,
    required this.orderId,
    required this.transactionId,
    required this.title,
    required this.seller,
    required this.quantity,
    required this.unitPrice,
    required this.serviceFee,
    required this.shippingFee,
    required this.co2Ton,
    required this.orderedAt,
    required this.estimatedArrival,
    required this.trackingNo,
    required this.paymentMethod,
    required this.status,
  });

  int get subtotal => unitPrice * quantity;
  int get total => subtotal + serviceFee + shippingFee;

  IndustriOrder copyWith({
    String? title,
    String? seller,
    int? quantity,
    int? unitPrice,
    int? serviceFee,
    int? shippingFee,
    double? co2Ton,
    DateTime? estimatedArrival,
    String? trackingNo,
    String? paymentMethod,
    IndustriOrderStatus? status,
  }) {
    return IndustriOrder(
      id: id,
      orderId: orderId,
      transactionId: transactionId,
      title: title ?? this.title,
      seller: seller ?? this.seller,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
      serviceFee: serviceFee ?? this.serviceFee,
      shippingFee: shippingFee ?? this.shippingFee,
      co2Ton: co2Ton ?? this.co2Ton,
      orderedAt: orderedAt,
      estimatedArrival: estimatedArrival ?? this.estimatedArrival,
      trackingNo: trackingNo ?? this.trackingNo,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'orderId': orderId,
      'transactionId': transactionId,
      'title': title,
      'seller': seller,
      'quantity': quantity,
      'unitPrice': unitPrice,
      'serviceFee': serviceFee,
      'shippingFee': shippingFee,
      'co2Ton': co2Ton,
      'orderedAt': orderedAt.toIso8601String(),
      'estimatedArrival': estimatedArrival.toIso8601String(),
      'trackingNo': trackingNo,
      'paymentMethod': paymentMethod,
      'status': industriOrderStatusToStorage(status),
    };
  }

  factory IndustriOrder.fromJson(Map<String, dynamic> json) {
    return IndustriOrder(
      id: json['id'] as String? ?? '',
      orderId: json['orderId'] as String? ?? '',
      transactionId: json['transactionId'] as String? ?? '',
      title: json['title'] as String? ?? '',
      seller: json['seller'] as String? ?? '',
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      unitPrice: (json['unitPrice'] as num?)?.toInt() ?? 0,
      serviceFee: (json['serviceFee'] as num?)?.toInt() ?? 0,
      shippingFee: (json['shippingFee'] as num?)?.toInt() ?? 0,
      co2Ton: (json['co2Ton'] as num?)?.toDouble() ?? 0,
      orderedAt:
          DateTime.tryParse(json['orderedAt'] as String? ?? '') ??
          DateTime.now(),
      estimatedArrival:
          DateTime.tryParse(json['estimatedArrival'] as String? ?? '') ??
          DateTime.now(),
      trackingNo: json['trackingNo'] as String? ?? '',
      paymentMethod: json['paymentMethod'] as String? ?? 'Transfer Bank (VA)',
      status: industriOrderStatusFromStorage(json['status'] as String? ?? ''),
    );
  }
}

class AppCrudService {
  AppCrudService._();

  static final AppCrudService instance = AppCrudService._();

  static const String _farmerListingKey = 'bursa_farmer_listings_v1';
  static const String _mitraInventoryKey = 'bursa_mitra_inventory_v1';
  static const String _industriContractKey = 'bursa_industri_contract_v1';
  static const String _industriOrdersKey = 'bursa_industri_orders_v1';

  final ValueNotifier<List<FarmerListing>> farmerListings =
      ValueNotifier<List<FarmerListing>>(<FarmerListing>[]);
  final ValueNotifier<List<MitraInventoryItem>> mitraInventory =
      ValueNotifier<List<MitraInventoryItem>>(<MitraInventoryItem>[]);
  final ValueNotifier<List<IndustriContract>> industriContracts =
      ValueNotifier<List<IndustriContract>>(<IndustriContract>[]);
  final ValueNotifier<List<IndustriOrder>> industriOrders =
      ValueNotifier<List<IndustriOrder>>(<IndustriOrder>[]);

  final Random _random = Random();
  SharedPreferences? _prefs;

  Future<void> init() async {
    final prefs = await _ensurePrefs();
    farmerListings.value = _readItems(
      raw: prefs.getString(_farmerListingKey),
      parser: FarmerListing.fromJson,
    );
    mitraInventory.value = _readItems(
      raw: prefs.getString(_mitraInventoryKey),
      parser: MitraInventoryItem.fromJson,
    );
    industriContracts.value = _readItems(
      raw: prefs.getString(_industriContractKey),
      parser: IndustriContract.fromJson,
    );
    industriOrders.value = _readItems(
      raw: prefs.getString(_industriOrdersKey),
      parser: IndustriOrder.fromJson,
    );

    if (farmerListings.value.isEmpty) {
      farmerListings.value = _seedFarmerListings();
      await _persistFarmerListings();
    }
    if (mitraInventory.value.isEmpty) {
      mitraInventory.value = _seedMitraInventory();
      await _persistMitraInventory();
    }
    if (industriContracts.value.isEmpty) {
      industriContracts.value = _seedIndustriContracts();
      await _persistIndustriContracts();
    }
    if (industriOrders.value.isEmpty) {
      industriOrders.value = _seedIndustriOrders();
      await _persistIndustriOrders();
    }
  }

  Future<void> createFarmerListing(FarmerListing listing) async {
    final next = <FarmerListing>[listing, ...farmerListings.value];
    farmerListings.value = next;
    await _persistFarmerListings();
  }

  Future<void> updateFarmerListing(FarmerListing listing) async {
    final next = farmerListings.value.map((item) {
      if (item.id == listing.id) {
        return listing;
      }
      return item;
    }).toList();
    farmerListings.value = next;
    await _persistFarmerListings();
  }

  Future<void> deleteFarmerListing(String id) async {
    farmerListings.value = farmerListings.value
        .where((item) => item.id != id)
        .toList();
    await _persistFarmerListings();
  }

  Future<void> createMitraInventory(MitraInventoryItem item) async {
    final next = <MitraInventoryItem>[item, ...mitraInventory.value];
    mitraInventory.value = next;
    await _persistMitraInventory();
  }

  Future<void> updateMitraInventory(MitraInventoryItem item) async {
    final next = mitraInventory.value.map((current) {
      if (current.id == item.id) {
        return item;
      }
      return current;
    }).toList();
    mitraInventory.value = next;
    await _persistMitraInventory();
  }

  Future<void> deleteMitraInventory(String id) async {
    mitraInventory.value = mitraInventory.value
        .where((item) => item.id != id)
        .toList();
    await _persistMitraInventory();
  }

  Future<void> createIndustriContract(IndustriContract contract) async {
    final next = <IndustriContract>[contract, ...industriContracts.value];
    industriContracts.value = next;
    await _persistIndustriContracts();
  }

  Future<void> updateIndustriContract(IndustriContract contract) async {
    final next = industriContracts.value.map((current) {
      if (current.id == contract.id) {
        return contract;
      }
      return current;
    }).toList();
    industriContracts.value = next;
    await _persistIndustriContracts();
  }

  Future<void> deleteIndustriContract(String id) async {
    industriContracts.value = industriContracts.value
        .where((item) => item.id != id)
        .toList();
    await _persistIndustriContracts();
  }

  Future<void> createIndustriOrder(IndustriOrder order) async {
    final next = <IndustriOrder>[order, ...industriOrders.value];
    industriOrders.value = next;
    await _persistIndustriOrders();
  }

  Future<void> updateIndustriOrderStatus(
    String id,
    IndustriOrderStatus status,
  ) async {
    final next = industriOrders.value.map((order) {
      if (order.id == id) {
        return order.copyWith(status: status);
      }
      return order;
    }).toList();
    industriOrders.value = next;
    await _persistIndustriOrders();
  }

  Future<void> deleteIndustriOrder(String id) async {
    industriOrders.value = industriOrders.value
        .where((order) => order.id != id)
        .toList();
    await _persistIndustriOrders();
  }

  String nextId(String prefix) {
    final millis = DateTime.now().millisecondsSinceEpoch;
    final randomChunk = _random.nextInt(900) + 100;
    return '$prefix-$millis-$randomChunk';
  }

  String nextOrderDisplayId() {
    final now = DateTime.now();
    final yy = now.year.toString();
    final mm = now.month.toString().padLeft(2, '0');
    final dd = now.day.toString().padLeft(2, '0');
    final serial = (_random.nextInt(900) + 100).toString();
    return 'ORD-$yy$mm$dd-$serial';
  }

  String nextTrackingNo() {
    final now = DateTime.now();
    final serial = (_random.nextInt(9000) + 1000).toString();
    return 'TRK-${now.year}${now.month.toString().padLeft(2, '0')}$serial';
  }

  Future<void> _persistFarmerListings() async {
    final prefs = await _ensurePrefs();
    final encoded = farmerListings.value.map((item) => item.toJson()).toList();
    await prefs.setString(_farmerListingKey, jsonEncode(encoded));
  }

  Future<void> _persistMitraInventory() async {
    final prefs = await _ensurePrefs();
    final encoded = mitraInventory.value.map((item) => item.toJson()).toList();
    await prefs.setString(_mitraInventoryKey, jsonEncode(encoded));
  }

  Future<void> _persistIndustriContracts() async {
    final prefs = await _ensurePrefs();
    final encoded = industriContracts.value
        .map((item) => item.toJson())
        .toList();
    await prefs.setString(_industriContractKey, jsonEncode(encoded));
  }

  Future<void> _persistIndustriOrders() async {
    final prefs = await _ensurePrefs();
    final encoded = industriOrders.value.map((item) => item.toJson()).toList();
    await prefs.setString(_industriOrdersKey, jsonEncode(encoded));
  }

  Future<SharedPreferences> _ensurePrefs() async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }

  @visibleForTesting
  Future<void> debugResetForTest() async {
    final prefs = await _ensurePrefs();
    await prefs.remove(_farmerListingKey);
    await prefs.remove(_mitraInventoryKey);
    await prefs.remove(_industriContractKey);
    await prefs.remove(_industriOrdersKey);
    farmerListings.value = <FarmerListing>[];
    mitraInventory.value = <MitraInventoryItem>[];
    industriContracts.value = <IndustriContract>[];
    industriOrders.value = <IndustriOrder>[];
  }

  List<T> _readItems<T>({
    required String? raw,
    required T Function(Map<String, dynamic> json) parser,
  }) {
    if (raw == null || raw.isEmpty) {
      return <T>[];
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) {
        return <T>[];
      }
      return decoded.whereType<Map>().map((item) {
        final json = item.map((key, value) => MapEntry(key.toString(), value));
        return parser(json);
      }).toList();
    } catch (_) {
      return <T>[];
    }
  }

  List<FarmerListing> _seedFarmerListings() {
    final now = DateTime.now();
    return <FarmerListing>[
      FarmerListing(
        id: nextId('listing'),
        title: 'Sekam Padi',
        seller: 'Pengguna',
        weightKg: 500,
        location: 'Karawang, Jawa Barat',
        distanceKm: 3.5,
        pricePerKg: 1600,
        status: 'Tersedia',
        waNumber: '+62 812-0000-0001',
        createdAt: now.subtract(const Duration(days: 2)),
      ),
      FarmerListing(
        id: nextId('listing'),
        title: 'Tongkol Jagung',
        seller: 'Bu Siti Aminah',
        weightKg: 300,
        location: 'Subang, Jawa Barat',
        distanceKm: 4.2,
        pricePerKg: 1500,
        status: 'Tersedia',
        waNumber: '+62 813-4567-8901',
        createdAt: now.subtract(const Duration(days: 1)),
      ),
    ];
  }

  List<MitraInventoryItem> _seedMitraInventory() {
    final now = DateTime.now();
    return <MitraInventoryItem>[
      MitraInventoryItem(
        id: nextId('inventory'),
        title: 'Biochar Sekam',
        sourceMaterial: 'Sekam Padi',
        stockKg: 850,
        quality: 'Premium',
        pricePerKg: 3500,
        status: 'Siap Jual',
        createdAt: now.subtract(const Duration(days: 3)),
      ),
      MitraInventoryItem(
        id: nextId('inventory'),
        title: 'Biomass Pellet',
        sourceMaterial: 'Tongkol Jagung',
        stockKg: 650,
        quality: 'Standar',
        pricePerKg: 2800,
        status: 'Siap Jual',
        createdAt: now.subtract(const Duration(days: 1)),
      ),
    ];
  }

  List<IndustriContract> _seedIndustriContracts() {
    final now = DateTime.now();
    return <IndustriContract>[
      IndustriContract(
        id: nextId('contract'),
        name: 'Pengadaan Biochar 50 Ton',
        volumeTon: 50,
        durationMonths: 6,
        targetPricePerKg: 4000,
        status: 'Terbuka',
        createdAt: now.subtract(const Duration(days: 6)),
      ),
      IndustriContract(
        id: nextId('contract'),
        name: 'Pengadaan Pellet 100 Ton',
        volumeTon: 100,
        durationMonths: 12,
        targetPricePerKg: 3200,
        status: 'Terbuka',
        createdAt: now.subtract(const Duration(days: 2)),
      ),
    ];
  }

  List<IndustriOrder> _seedIndustriOrders() {
    return <IndustriOrder>[
      IndustriOrder(
        id: nextId('order'),
        orderId: 'ORD-2026-0312',
        transactionId: 'TRX-20260328-7441',
        title: 'Biochar Sekam',
        seller: 'PT Bio Energy',
        quantity: 2000,
        unitPrice: 3500,
        serviceFee: 0,
        shippingFee: 0,
        co2Ton: 2.8,
        orderedAt: DateTime(2026, 3, 28),
        estimatedArrival: DateTime(2026, 4, 3),
        trackingNo: 'TRK-2026-8945',
        paymentMethod: 'Transfer Bank (VA)',
        status: IndustriOrderStatus.active,
      ),
      IndustriOrder(
        id: nextId('order'),
        orderId: 'ORD-2026-0287',
        transactionId: 'TRX-20260325-8891',
        title: 'Biomass Pellet',
        seller: 'CV Green Solution',
        quantity: 1500,
        unitPrice: 3000,
        serviceFee: 0,
        shippingFee: 0,
        co2Ton: 1.9,
        orderedAt: DateTime(2026, 3, 21),
        estimatedArrival: DateTime(2026, 3, 25),
        trackingNo: 'TRK-2026-7710',
        paymentMethod: 'Transfer Bank (VA)',
        status: IndustriOrderStatus.completed,
      ),
    ];
  }
}
