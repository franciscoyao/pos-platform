import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:pos_core/pos_core.dart';

/// Authenticated staff terminal state with persisted restaurant and mode.
class StaffSession extends ChangeNotifier {
  StaffSession({required this.api, required this.database});

  final PosApi api;
  final AppDatabase database;

  bool ready = false;
  String? startupError;
  Map<String, dynamic>? user;
  List<Map<String, dynamic>> restaurants = [];
  String? selectedRestaurantId;
  String? mode;
  String? loginError;
  bool busy = false;

  bool get authenticated => user != null;

  Map<String, dynamic>? get selectedRestaurant {
    for (final r in restaurants) {
      if (r['id'] == selectedRestaurantId) return r;
    }
    return null;
  }

  /// Role for the selected restaurant (owner/manager get full access).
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

  /// Modes available for the selected restaurant.
  List<String> get availableModes {
    final rest = selectedRestaurantId;
    if (rest == null) return const [];
    final role = roleFor(rest);
    if (role == 'owner' || role == 'manager') {
      return const ['waiter', 'cashier', 'kitchen', 'bar'];
    }
    switch (role) {
      case 'waiter':
        return const ['waiter'];
      case 'cashier':
        return const ['cashier'];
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
            await _applyTerminalPrefs();
          } on PosApiException catch (e) {
            if (e.statusCode == 401 || e.statusCode == 403) {
              await _clearSession();
            } else {
              // Offline start: keep cached user so drafts remain reachable.
              user = jsonMap(saved['user']);
              final prefsRaw = await database.getPrefPayload('staff_prefs');
              if (prefsRaw != null && prefsRaw.isNotEmpty) {
                final p = jsonMap(jsonDecode(prefsRaw));
                selectedRestaurantId = p['restaurant_id'] as String?;
                mode = p['mode'] as String?;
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
    String? savedMode;
    if (prefsRaw != null && prefsRaw.isNotEmpty) {
      final p = jsonMap(jsonDecode(prefsRaw));
      savedRest = p['restaurant_id'] as String?;
      savedMode = p['mode'] as String?;
    }
    if (savedRest != null && restaurants.any((r) => r['id'] == savedRest) && roleFor(savedRest).isNotEmpty) {
      selectedRestaurantId = savedRest;
    } else {
      selectedRestaurantId = restaurants.firstWhere(
        (r) => roleFor(jsonString(r, 'id')).isNotEmpty,
        orElse: () => <String, dynamic>{},
      )['id'] as String?;
    }
    final modes = availableModes;
    if (savedMode != null && modes.contains(savedMode)) {
      mode = savedMode;
    } else if (modes.isNotEmpty) {
      mode = modes.first;
    } else {
      mode = null;
    }
  }

  Future<bool> login(String email, String pin) async {
    busy = true;
    loginError = null;
    notifyListeners();
    try {
      final resp = jsonMap(await api.postJson('/api/v1/auth/login', body: {
        'email': email.trim(),
        'pin': pin.trim(),
      }));
      final token = jsonString(resp, 'token');
      if (token.isEmpty) throw const PosApiException('Login failed: no token returned.');
      api.authToken = token;
      user = jsonMap(resp['user']);
      await _loadRestaurants();
      await _applyTerminalPrefs();
      await database.setPrefPayload('staff_session', jsonEncode({'token': token, 'user': user}));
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

  Future<void> selectRestaurant(String id) async {
    selectedRestaurantId = id;
    final modes = availableModes;
    if (mode == null || !modes.contains(mode)) {
      mode = modes.isEmpty ? null : modes.first;
    }
    await _persistPrefs();
    notifyListeners();
  }

  Future<void> selectMode(String next) async {
    mode = next;
    await _persistPrefs();
    notifyListeners();
  }

  Future<void> _persistPrefs() async {
    await database.setPrefPayload('staff_prefs', jsonEncode({
      'restaurant_id': selectedRestaurantId,
      'mode': mode,
    }));
  }

  Future<void> refreshRestaurants() async {
    try {
      await _loadRestaurants();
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
