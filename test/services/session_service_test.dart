import 'package:bursa_app/backend/models/app_user.dart';
import 'package:bursa_app/backend/services/session_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'session service supports create-read-update-delete account flow',
    () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final session = SessionService.instance;
      await session.debugResetForTest();
      await session.init();

      final account = AppUser(
        fullName: 'Budi Santoso',
        waNumber: '+62 812 1111 2222',
        organizationName: 'Gapoktan Maju',
        role: AppRole.farmer,
        rolePin: '0000',
        registeredAt: DateTime(2026, 5, 18, 10, 0),
      );

      await session.register(account);
      expect(session.user?.fullName, 'Budi Santoso');
      expect(session.accountsForRole(AppRole.farmer).length, 1);

      await session.updateProfile(
        fullName: 'Budi S.',
        waNumber: '+62 812 3333 4444',
        organizationName: 'Gapoktan Jaya',
      );
      expect(session.user?.fullName, 'Budi S.');
      expect(session.user?.waNumber, '+62 812 3333 4444');

      final toDelete = session.user;
      expect(toDelete, isNotNull);
      final deleted = await session.deleteAccount(toDelete!);
      expect(deleted, isTrue);
      expect(session.user, isNull);
      expect(session.accountsForRole(AppRole.farmer), isEmpty);
    },
  );
}
