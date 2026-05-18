import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bursa_app/backend/models/app_user.dart';
import 'package:bursa_app/backend/services/session_service.dart';

class ProfileRealtimeService {
  ProfileRealtimeService._();

  static final ProfileRealtimeService instance = ProfileRealtimeService._();
  static const String _storageKey = 'bursa_profile_realtime_v1';

  final ValueNotifier<int> revision = ValueNotifier<int>(0);

  SharedPreferences? _prefs;
  Map<String, _ProfileRealtimeRecord> _records = {};
  VoidCallback? _sessionListener;

  Future<void> init() async {
    final prefs = await _ensurePrefs();
    _records = _readRecords(prefs);
    if (_sessionListener == null) {
      _sessionListener = _notifyChanged;
      SessionService.instance.userNotifier.addListener(_sessionListener!);
    }
    _notifyChanged();
  }

  String text(String key, {String fallback = ''}) {
    final record = _recordForCurrentUser();
    if (record == null) {
      return fallback;
    }
    return record.texts[key] ?? fallback;
  }

  bool flag(String key, {bool fallback = false}) {
    final record = _recordForCurrentUser();
    if (record == null) {
      return fallback;
    }
    return record.flags[key] ?? fallback;
  }

  DateTime? lastUpdatedAt() {
    return _recordForCurrentUser()?.updatedAt;
  }

  Future<void> setText(String key, String value) async {
    final accountKey = _currentAccountKey();
    if (accountKey == null) {
      return;
    }
    final record = _records[accountKey] ?? _ProfileRealtimeRecord.empty();
    final nextTexts = <String, String>{...record.texts};
    nextTexts[key] = value.trim();
    _records[accountKey] = record.copyWith(
      texts: nextTexts,
      updatedAt: DateTime.now(),
    );
    await _persist();
    _notifyChanged();
  }

  Future<void> deleteText(String key) async {
    final accountKey = _currentAccountKey();
    if (accountKey == null) {
      return;
    }
    final record = _records[accountKey];
    if (record == null) {
      return;
    }
    final nextTexts = <String, String>{...record.texts};
    nextTexts.remove(key);
    _records[accountKey] = record.copyWith(
      texts: nextTexts,
      updatedAt: DateTime.now(),
    );
    await _persist();
    _notifyChanged();
  }

  Future<void> setFlag(String key, bool value) async {
    final accountKey = _currentAccountKey();
    if (accountKey == null) {
      return;
    }
    final record = _records[accountKey] ?? _ProfileRealtimeRecord.empty();
    final nextFlags = <String, bool>{...record.flags};
    nextFlags[key] = value;
    _records[accountKey] = record.copyWith(
      flags: nextFlags,
      updatedAt: DateTime.now(),
    );
    await _persist();
    _notifyChanged();
  }

  Future<void> deleteFlag(String key) async {
    final accountKey = _currentAccountKey();
    if (accountKey == null) {
      return;
    }
    final record = _records[accountKey];
    if (record == null) {
      return;
    }
    final nextFlags = <String, bool>{...record.flags};
    nextFlags.remove(key);
    _records[accountKey] = record.copyWith(
      flags: nextFlags,
      updatedAt: DateTime.now(),
    );
    await _persist();
    _notifyChanged();
  }

  Future<void> setTexts(Map<String, String> values) async {
    final accountKey = _currentAccountKey();
    if (accountKey == null || values.isEmpty) {
      return;
    }
    final record = _records[accountKey] ?? _ProfileRealtimeRecord.empty();
    final nextTexts = <String, String>{...record.texts};
    values.forEach((key, value) {
      nextTexts[key] = value.trim();
    });
    _records[accountKey] = record.copyWith(
      texts: nextTexts,
      updatedAt: DateTime.now(),
    );
    await _persist();
    _notifyChanged();
  }

  Future<void> setFlags(Map<String, bool> values) async {
    final accountKey = _currentAccountKey();
    if (accountKey == null || values.isEmpty) {
      return;
    }
    final record = _records[accountKey] ?? _ProfileRealtimeRecord.empty();
    final nextFlags = <String, bool>{...record.flags};
    nextFlags.addAll(values);
    _records[accountKey] = record.copyWith(
      flags: nextFlags,
      updatedAt: DateTime.now(),
    );
    await _persist();
    _notifyChanged();
  }

  _ProfileRealtimeRecord? _recordForCurrentUser() {
    final accountKey = _currentAccountKey();
    if (accountKey == null) {
      return null;
    }
    return _records[accountKey];
  }

  String? _currentAccountKey() {
    final user = SessionService.instance.user;
    if (user == null) {
      return null;
    }
    return _accountKey(user);
  }

  String _accountKey(AppUser user) {
    return '${appRoleToStorage(user.role)}|${user.registeredAt.toIso8601String()}';
  }

  Map<String, _ProfileRealtimeRecord> _readRecords(SharedPreferences prefs) {
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) {
      return {};
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        return {};
      }
      final records = <String, _ProfileRealtimeRecord>{};
      decoded.forEach((key, value) {
        if (value is Map<String, dynamic>) {
          records[key] = _ProfileRealtimeRecord.fromJson(value);
        } else if (value is Map) {
          records[key] = _ProfileRealtimeRecord.fromJson(
            value.map(
              (mapKey, mapValue) => MapEntry(mapKey.toString(), mapValue),
            ),
          );
        }
      });
      return records;
    } catch (_) {
      return {};
    }
  }

  Future<void> _persist() async {
    final prefs = await _ensurePrefs();
    final encoded = _records.map((key, value) => MapEntry(key, value.toJson()));
    await prefs.setString(_storageKey, jsonEncode(encoded));
  }

  Future<SharedPreferences> _ensurePrefs() async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }

  void _notifyChanged() {
    revision.value = revision.value + 1;
  }
}

class _ProfileRealtimeRecord {
  final Map<String, String> texts;
  final Map<String, bool> flags;
  final DateTime updatedAt;

  const _ProfileRealtimeRecord({
    required this.texts,
    required this.flags,
    required this.updatedAt,
  });

  factory _ProfileRealtimeRecord.empty() {
    return _ProfileRealtimeRecord(
      texts: const <String, String>{},
      flags: const <String, bool>{},
      updatedAt: DateTime.now(),
    );
  }

  factory _ProfileRealtimeRecord.fromJson(Map<String, dynamic> json) {
    final textsRaw = json['texts'];
    final flagsRaw = json['flags'];
    final texts = <String, String>{};
    final flags = <String, bool>{};

    if (textsRaw is Map) {
      textsRaw.forEach((key, value) {
        texts[key.toString()] = value?.toString() ?? '';
      });
    }
    if (flagsRaw is Map) {
      flagsRaw.forEach((key, value) {
        flags[key.toString()] = value == true;
      });
    }

    final updatedAt =
        DateTime.tryParse(json['updatedAt'] as String? ?? '') ?? DateTime.now();

    return _ProfileRealtimeRecord(
      texts: texts,
      flags: flags,
      updatedAt: updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'texts': texts,
      'flags': flags,
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  _ProfileRealtimeRecord copyWith({
    Map<String, String>? texts,
    Map<String, bool>? flags,
    DateTime? updatedAt,
  }) {
    return _ProfileRealtimeRecord(
      texts: texts ?? this.texts,
      flags: flags ?? this.flags,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
