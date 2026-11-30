import 'dart:convert';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';
import '../models/auth_models.dart';

/// Persists device identity, active branch selection, cached user RBAC profile,
/// and last-sync metadata inside a dedicated Hive box (`device_session_box`).
class DeviceSessionStorage {
  static const String boxName = 'glass_alu_device_session';
  static const String _kDeviceId = 'device_id';
  static const String _kUserProfile = 'user_profile';
  static const String _kActiveBranchId = 'active_branch_id';
  static const String _kLastSyncIso = 'last_sync_iso';

  late final Box<String> _box;

  Future<void> init() async {
    _box = await Hive.openBox<String>(boxName);
    if (!_box.containsKey(_kDeviceId)) {
      await _box.put(_kDeviceId, const Uuid().v4());
    }
  }

  String get deviceId => _box.get(_kDeviceId) ?? 'unknown-device';

  Future<void> saveUserProfile(UserProfileDto profile) async {
    await _box.put(_kUserProfile, jsonEncode(profile.toJson()));
    if (profile.branchId != null && activeBranchId == null) {
      await setActiveBranchId(profile.branchId!);
    }
  }

  UserProfileDto? getUserProfile() {
    final raw = _box.get(_kUserProfile);
    if (raw == null || raw.isEmpty) return null;
    try {
      return UserProfileDto.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  String? get activeBranchId => _box.get(_kActiveBranchId);

  Future<void> setActiveBranchId(String branchId) =>
      _box.put(_kActiveBranchId, branchId);

  DateTime? get lastSyncAt {
    final raw = _box.get(_kLastSyncIso);
    return raw != null ? DateTime.tryParse(raw) : null;
  }

  Future<void> setLastSyncAt(DateTime timestamp) =>
      _box.put(_kLastSyncIso, timestamp.toUtc().toIso8601String());

  Future<void> clearUserSession() async {
    await _box.delete(_kUserProfile);
    // Keep deviceId & activeBranchId across user logouts on shared shop-floor tablets
  }
}
