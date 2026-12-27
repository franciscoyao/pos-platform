import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:pos_core/pos_core.dart';

/// Session contract needed by the shared operational pages (waiter/cashier/KDS).
abstract class OpsSession implements Listenable {
  PosApi get api;
  AppDatabase get database;
  String? get selectedRestaurantId;
  Map<String, dynamic>? get selectedRestaurant;
  Map<String, dynamic>? get user;
  List<Map<String, dynamic>> get restaurants;
  String roleFor(String restaurantId);
  Future<void> selectRestaurant(String id);
}

/// Authenticated staff terminal state with persisted restaurant and mode.
class StaffSession extends ChangeNotifier implements OpsSession {
  StaffSession({required this.api, required this.database});

  @override
  final PosApi api;
  @override
  final AppDatabase database;

  bool ready = false;
  String? startupError;
  @override
  Map<String, dynamic>? user;
  @override
  List<Map<String, dynamic>> restaurants = [];
  @override
  String? selectedRestaurantId;
  String? mode;
  String? loginError;
  bool busy = false;

  bool get authenticated => user != null;

  @override
  Map<String, dynamic>? get selectedRestaurant {
    for (final r in restaurants) {
      if (r['id'] == selectedRestaurantId) return r;
    }
    return null;
  }

  /// Role for the user at the given restaurant (empty when not a member).
  @override
  String roleFor(String restaurantId) {
    final u = user;
    if (u == null) return '';
    if (jsonBool(u, 'is_owner')) return 'owner';
    for (final m in jsonMapList(u['memberships'])) {
      if (m['restaurant_id'] == restaurantId && !jsonBool(m, 'archived')) {
        return jsonString(m, 'role');
      }
    }
    return '';
  }

  static List<String> _modesForRole(String role) {
    switch (role) {
      case 'waiter':
      case 'cashier':
        return const ['waiter'];
      case 'kitchen':
        return const ['kitchen'];
      case 'bar':
        return const ['bar'];
      case 'kiosk':
        return const ['kiosk'];
      default:
        return const [];
    }
  }

  /// Modes available for the selected restaurant. Owner/manager accounts use
  /// the Admin app for terminal work, so they get no Staff modes here.
  List<String> get availableModes {
    final rest = selectedRestaurantId;
    if (rest == null) return const [];
    return _modesForRole(roleFor(rest));
  }

  /// Whether the signed-in user has at least one Staff terminal role.
  bool get hasOperationalAccess => restaurants.any(
    (r) => _modesForRole(roleFor(jsonString(r, 'id'))).isNotEmpty,
  );

  static bool _userHasOperationalRole(Map<String, dynamic>? u) {
    if (u == null || jsonBool(u, 'is_owner')) return false;
    for (final m in jsonMapList(u['memberships'])) {
      if (jsonBool(m, 'archived')) continue;
      if (_modesForRole(jsonString(m, 'role')).isNotEmpty) return true;
    }
    return false;
  }

  static const managerLoginError =
      'Esta conta de gestão usa a app Admin. O POS Staff destina-se a funcionários e quiosque.';

  Future<void> initialize() async {
    ready = false;
    startupError = null;
    notifyListeners();
    try {
      final raw = await database.getPrefPayload('staff_session');
      if (raw != null && raw.isNotEmpty) {
        final saved = jsonMap(jsonDecode(raw));
        final token = jsonString(saved, 'token');
        if (token.isNotEmpty) {
          api.authToken = token;
          try {
            final me = jsonMap(await api.getJson('/api/v1/auth/me'));
            final inner = me['user'];
            user = inner is Map ? jsonMap(inner) : me;
            await _loadRestaurants();
            await _persistSession(token);
            if (!hasOperationalAccess) {
              await _clearSession();
              loginError = managerLoginError;
            } else {
              await _applyTerminalPrefs();
            }
          } on PosApiException catch (e) {
            if (e.statusCode == 401 || e.statusCode == 403) {
              await _clearSession();
            } else {
              // Offline start: keep cached user/restaurants so drafts remain reachable.
              user = jsonMap(saved['user']);
              restaurants = jsonMapList(saved['restaurants']);
              if (!_userHasOperationalRole(user)) {
                await _clearSession();
                loginError = managerLoginError;
              } else {
                await _applyTerminalPrefs();
              }
            }
          }
        }
      }
    } catch (e) {
      startupError = e.toString();
    } finally {
      ready = true;
      notifyListeners();
    }
  }

  Future<void> _loadRestaurants() async {
    final raw = await api.getJson('/api/v1/restaurants');
    restaurants = jsonMapList(raw);
  }

  Future<void> _applyTerminalPrefs() async {
    if (restaurants.isEmpty) {
      selectedRestaurantId = null;
      mode = null;
      return;
    }
    final prefsRaw = await database.getPrefPayload('staff_prefs');
    String? savedRest;
    if (prefsRaw != null && prefsRaw.isNotEmpty) {
      final p = jsonMap(jsonDecode(prefsRaw));
      savedRest = p['restaurant_id'] as String?;
    }
    if (savedRest != null &&
        restaurants.any((r) => r['id'] == savedRest) &&
        roleFor(savedRest).isNotEmpty) {
      selectedRestaurantId = savedRest;
    } else {
      selectedRestaurantId =
          restaurants.firstWhere(
                (r) => roleFor(jsonString(r, 'id')).isNotEmpty,
                orElse: () => <String, dynamic>{},
              )['id']
              as String?;
    }
    final modes = availableModes;
    mode = modes.isEmpty ? null : modes.first;
  }

  Future<bool> login(String email, String pin) async {
    busy = true;
    loginError = null;
    notifyListeners();
    try {
      final resp = jsonMap(
        await api.postJson(
          '/api/v1/auth/login',
          body: {'email': email.trim(), 'pin': pin.trim()},
        ),
      );
      final token = jsonString(resp, 'token');
      if (token.isEmpty) {
        throw const PosApiException('Login failed: no token returned.');
      }
      api.authToken = token;
      user = jsonMap(resp['user']);
      await _loadRestaurants();
      if (!hasOperationalAccess) {
        await _clearSession();
        loginError = managerLoginError;
        return false;
      }
      await _applyTerminalPrefs();
      await _persistSession(token);
      if (selectedRestaurantId != null) await _persistPrefs();
      return true;
    } on PosApiException catch (e) {
      loginError = e.message;
      return false;
    } catch (e) {
      loginError = e.toString();
      return false;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  @override
  Future<void> selectRestaurant(String id) async {
    selectedRestaurantId = id;
    final modes = availableModes;
    if (mode == null || !modes.contains(mode)) {
      mode = modes.isEmpty ? null : modes.first;
    }
    await _persistPrefs();
    notifyListeners();
  }

  Future<void> _persistSession(String token) async {
    await database.setPrefPayload(
      'staff_session',
      jsonEncode({'token': token, 'user': user, 'restaurants': restaurants}),
    );
  }

  Future<void> _persistPrefs() async {
    await database.setPrefPayload(
      'staff_prefs',
      jsonEncode({'restaurant_id': selectedRestaurantId}),
    );
  }

  Future<void> refreshRestaurants() async {
    try {
      await _loadRestaurants();
      final token = api.authToken;
      if (token != null && token.isNotEmpty) {
        await _persistSession(token);
      }
      if (restaurants.every((r) => r['id'] != selectedRestaurantId)) {
        await _applyTerminalPrefs();
      }
      notifyListeners();
    } catch (_) {
      // Keep cached restaurants when offline.
    }
  }

  Future<void> logout() async {
    try {
      await api.postJson('/api/v1/auth/logout', body: {});
    } catch (_) {}
    await _clearSession();
    notifyListeners();
  }

  Future<void> _clearSession() async {
    api.authToken = null;
    user = null;
    restaurants = [];
    selectedRestaurantId = null;
    mode = null;
    await database.removePref('staff_session');
  }
}
