import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bursa_app/backend/models/app_user.dart';

class SessionService {
  SessionService._();

  static final SessionService instance = SessionService._();
  static const String _legacyUserKey = 'bursa_app_user_v1';
  static const String _accountsKey = 'bursa_app_accounts_v2';
  static const String _activeAccountKey = 'bursa_app_active_account_v2';

  final ValueNotifier<AppUser?> userNotifier = ValueNotifier<AppUser?>(null);

  SharedPreferences? _prefs;
  AppUser? _user;
  List<AppUser> _accounts = [];

  AppUser? get user => _user;
  bool get isRegistered => _user != null;
  List<AppUser> get accounts => List.unmodifiable(_accounts);

  Future<void> init() async {
    final prefs = await _ensurePrefs();
    _accounts = _readAccounts(prefs);

    if (_accounts.isEmpty) {
      final legacyUser = _readLegacyUser(prefs);
      if (legacyUser != null) {
        final migrated = _normalizeUser(legacyUser);
        _accounts = [migrated];
        await _persistAccounts(prefs);
        await prefs.remove(_legacyUserKey);
        await _setActiveAccount(migrated, prefs: prefs);
        return;
      }
    }

    final activeKey = prefs.getString(_activeAccountKey);
    if (activeKey == null || activeKey.isEmpty) {
      _setUser(null);
      return;
    }

    AppUser? activeUser;
    for (final account in _accounts) {
      if (_accountKey(account) == activeKey) {
        activeUser = account;
        break;
      }
    }

    if (activeUser == null) {
      _setUser(null);
      return;
    }
    _setUser(activeUser);
  }

  Future<void> register(AppUser user) async {
    final prefs = await _ensurePrefs();
    final normalized = _normalizeUser(user);
    _upsertAccount(normalized);
    await _persistAccounts(prefs);
    await _setActiveAccount(normalized, prefs: prefs);
  }

  Future<void> updateProfile({
    required String fullName,
    required String waNumber,
    required String organizationName,
  }) async {
    if (_user == null) {
      return;
    }
    final prefs = await _ensurePrefs();
    final previousKey = _accountKey(_user!);
    final updated = _normalizeUser(
      _user!.copyWith(
        fullName: fullName,
        waNumber: waNumber,
        organizationName: organizationName,
      ),
    );

    _accounts.removeWhere((account) => _accountKey(account) == previousKey);
    _upsertAccount(updated);
    await _persistAccounts(prefs);
    await _setActiveAccount(updated, prefs: prefs);
  }

  List<AppUser> accountsForRole(AppRole role) {
    final filtered = _accounts
        .where((account) => account.role == role)
        .toList();
    filtered.sort((a, b) => b.registeredAt.compareTo(a.registeredAt));
    return filtered;
  }

  Future<bool> activateAccount(AppUser account) async {
    final prefs = await _ensurePrefs();
    final key = _accountKey(account);
    AppUser? existing;
    for (final item in _accounts) {
      if (_accountKey(item) == key) {
        existing = item;
        break;
      }
    }
    if (existing == null) {
      return false;
    }
    await _setActiveAccount(existing, prefs: prefs);
    return true;
  }

  Future<bool> deleteAccount(AppUser account) async {
    final prefs = await _ensurePrefs();
    final key = _accountKey(account);
    final before = _accounts.length;
    _accounts.removeWhere((item) => _accountKey(item) == key);
    if (_accounts.length == before) {
      return false;
    }

    await _persistAccounts(prefs);

    final active = _user;
    if (active != null && _accountKey(active) == key) {
      if (_accounts.isEmpty) {
        await prefs.remove(_activeAccountKey);
        _setUser(null);
      } else {
        _accounts.sort((a, b) => b.registeredAt.compareTo(a.registeredAt));
        await _setActiveAccount(_accounts.first, prefs: prefs);
      }
    } else {
      userNotifier.value = _user;
    }
    return true;
  }

  Future<void> clearSession() async {
    final prefs = await _ensurePrefs();
    await prefs.remove(_activeAccountKey);
    _setUser(null);
  }

  void _upsertAccount(AppUser user) {
    final key = _accountKey(user);
    _accounts.removeWhere((account) => _accountKey(account) == key);
    _accounts.add(user);
  }

  List<AppUser> _readAccounts(SharedPreferences prefs) {
    final raw = prefs.getString(_accountsKey);
    if (raw == null || raw.isEmpty) {
      return [];
    }
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      final parsed = decoded
          .whereType<Map<dynamic, dynamic>>()
          .map(
            (item) => AppUser.fromJson(
              item.map((key, value) => MapEntry(key.toString(), value)),
            ),
          )
          .map(_normalizeUser)
          .toList();
      final dedup = <String, AppUser>{};
      for (final account in parsed) {
        dedup[_accountKey(account)] = account;
      }
      return dedup.values.toList();
    } catch (_) {
      return [];
    }
  }

  AppUser? _readLegacyUser(SharedPreferences prefs) {
    final raw = prefs.getString(_legacyUserKey);
    if (raw == null || raw.isEmpty) {
      return null;
    }
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return AppUser.fromJson(decoded);
    } catch (_) {
      return null;
    }
  }

  Future<void> _persistAccounts(SharedPreferences prefs) async {
    final encoded = _accounts.map((account) => account.toJson()).toList();
    await prefs.setString(_accountsKey, jsonEncode(encoded));
  }

  Future<void> _setActiveAccount(
    AppUser account, {
    required SharedPreferences prefs,
  }) async {
    await prefs.setString(_activeAccountKey, _accountKey(account));
    _setUser(account);
  }

  Future<SharedPreferences> _ensurePrefs() async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }

  AppUser _normalizeUser(AppUser user) {
    return user.copyWith(
      fullName: user.fullName.trim(),
      waNumber: user.waNumber.trim(),
      organizationName: user.organizationName.trim(),
      rolePin: _normalizePin(user.rolePin),
    );
  }

  String _accountKey(AppUser user) {
    final role = appRoleToStorage(user.role);
    final wa = user.waNumber.replaceAll(RegExp(r'[^0-9+]'), '');
    final name = user.fullName.toLowerCase().trim();
    return '$role|$wa|$name';
  }

  String _normalizePin(String pin) {
    return pin.replaceAll(RegExp(r'[^0-9]'), '');
  }

  void _setUser(AppUser? user) {
    _user = user;
    userNotifier.value = user;
  }

  @visibleForTesting
  Future<void> debugResetForTest() async {
    final prefs = await _ensurePrefs();
    await prefs.remove(_legacyUserKey);
    await prefs.remove(_accountsKey);
    await prefs.remove(_activeAccountKey);
    _accounts = <AppUser>[];
    _setUser(null);
  }
}
