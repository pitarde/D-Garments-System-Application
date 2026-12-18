import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';

/// Set in main() (and overridden in tests).
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('SharedPreferences not initialised'),
);

final deviceStoreProvider = Provider<DeviceStore>(
  (ref) => DeviceStore(ref.watch(sharedPreferencesProvider)),
);

/// What this phone remembers between app openings. Nothing secret is kept
/// here: sign-in tokens are stored by Supabase itself.
class DeviceStore {
  DeviceStore(this._prefs);
  final SharedPreferences _prefs;

  static const _recentKey = 'recent_accounts';
  static const _requestKey = 'signup_request';
  static const _profileKey = 'cached_profile';
  static const _languageKey = 'language';
  static const _maxRecent = 5;

  /// Accounts not used for this long are logged out automatically (Ken's rule).
  static const inactivityLimit = Duration(days: 15);

  // ---- Recent accounts ----------------------------------------------------
  List<RecentAccount> recentAccounts() {
    final raw = _prefs.getString(_recentKey);
    if (raw == null) return const [];
    return (jsonDecode(raw) as List)
        .map((e) => RecentAccount.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> rememberAccount(RecentAccount account) async {
    final list = [
      account,
      ...recentAccounts().where((a) => a.email != account.email),
    ].take(_maxRecent).toList();
    await _prefs.setString(
      _recentKey,
      jsonEncode(list.map((a) => a.toJson()).toList()),
    );
  }

  Future<void> forgetAccount(String email) async {
    final list = recentAccounts().where((a) => a.email != email).toList();
    await _prefs.setString(
      _recentKey,
      jsonEncode(list.map((a) => a.toJson()).toList()),
    );
  }

  // ---- Last use (15-day automatic log-out) -----------------------------------
  DateTime? lastUsed(String userId) {
    final ms = _prefs.getInt('last_used_$userId');
    return ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms);
  }

  Future<void> markUsed(String userId, [DateTime? at]) => _prefs.setInt(
    'last_used_$userId',
    (at ?? DateTime.now()).millisecondsSinceEpoch,
  );

  bool isExpired(String userId, DateTime now) {
    final last = lastUsed(userId);
    return last != null && now.difference(last) > inactivityLimit;
  }

  // ---- Cached profile (lets the app open offline) ----------------------------
  Profile? cachedProfile(String userId) {
    final raw = _prefs.getString(_profileKey);
    if (raw == null) return null;
    final profile = Profile.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    return profile.id == userId ? profile : null;
  }

  Future<void> cacheProfile(Profile profile) =>
      _prefs.setString(_profileKey, jsonEncode(profile.toJson()));

  Future<void> clearProfile() => _prefs.remove(_profileKey);

  // ---- Sign-up request sent from this phone -------------------------------------
  SignupRequestRef? signupRequest() {
    final raw = _prefs.getString(_requestKey);
    if (raw == null) return null;
    final j = jsonDecode(raw) as Map<String, dynamic>;
    return SignupRequestRef(id: j['id'] as String, token: j['token'] as String);
  }

  Future<void> saveSignupRequest(SignupRequestRef ref) => _prefs.setString(
    _requestKey,
    jsonEncode({'id': ref.id, 'token': ref.token}),
  );

  Future<void> clearSignupRequest() => _prefs.remove(_requestKey);

  // ---- Language chosen before signing in -------------------------------------
  String? language() => _prefs.getString(_languageKey);
  Future<void> saveLanguage(String code) =>
      _prefs.setString(_languageKey, code);
}
