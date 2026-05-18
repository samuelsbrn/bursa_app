import 'package:bursa_app/backend/services/app_crud_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('app crud service supports create-read-update-delete flow', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final service = AppCrudService.instance;
    await service.debugResetForTest();
    await service.init();

    final listing = FarmerListing(
      id: service.nextId('listing'),
      title: 'Jerami Padi',
      seller: 'Tester',
      weightKg: 250,
      location: 'Bandung',
      distanceKm: 1.2,
      pricePerKg: 1400,
      status: 'Tersedia',
      waNumber: '+62 811-0000-1111',
      createdAt: DateTime.now(),
    );

    await service.createFarmerListing(listing);
    expect(
      service.farmerListings.value.any((item) => item.id == listing.id),
      isTrue,
    );

    await service.updateFarmerListing(
      listing.copyWith(pricePerKg: 1550, weightKg: 300),
    );
    final updatedListing = service.farmerListings.value.firstWhere(
      (item) => item.id == listing.id,
    );
    expect(updatedListing.pricePerKg, 1550);
    expect(updatedListing.weightKg, 300);

    await service.deleteFarmerListing(listing.id);
    expect(
      service.farmerListings.value.any((item) => item.id == listing.id),
      isFalse,
    );

    final order = IndustriOrder(
      id: service.nextId('order'),
      orderId: service.nextOrderDisplayId(),
      transactionId: 'TRX-UNIT-TEST',
      title: 'Biochar',
      seller: 'Mitra Test',
      quantity: 100,
      unitPrice: 3000,
      serviceFee: 2500,
      shippingFee: 15000,
      co2Ton: 0.5,
      orderedAt: DateTime.now(),
      estimatedArrival: DateTime.now().add(const Duration(days: 5)),
      trackingNo: service.nextTrackingNo(),
      paymentMethod: 'Transfer Bank (VA)',
      status: IndustriOrderStatus.active,
    );

    await service.createIndustriOrder(order);
    expect(
      service.industriOrders.value.any((item) => item.id == order.id),
      isTrue,
    );

    await service.updateIndustriOrderStatus(
      order.id,
      IndustriOrderStatus.completed,
    );
    final updatedOrder = service.industriOrders.value.firstWhere(
      (item) => item.id == order.id,
    );
    expect(updatedOrder.status, IndustriOrderStatus.completed);

    await service.deleteIndustriOrder(order.id);
    expect(
      service.industriOrders.value.any((item) => item.id == order.id),
      isFalse,
    );
  });
}
