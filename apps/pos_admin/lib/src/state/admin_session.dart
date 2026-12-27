import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:pos_core/ops.dart';
import 'package:pos_core/pos_core.dart';

/// Admin session state persisted on-device (token, user and selected
/// restaurant). All business data is fetched from the Go API.
class AdminSession extends ChangeNotifier implements OpsSession {
  AdminSession({required this.api, required this.database});

  @override
  final PosApi api;
  @override
  final AppDatabase database;

  bool ready = false;
  bool needsSetup = false;
  String? organizationName;
  String? token;
  @override
  Map<String, dynamic>? user;
  @override
  List<Map<String, dynamic>> restaurants = [];
  @override
  String? selectedRestaurantId;
  String? startupError;

  static const _sessionKey = 'admin_session';
  static const _selectedKey = 'admin_selected_restaurant';

  bool get isAuthenticated => token != null && token!.isNotEmpty;

  /// Role for the selected restaurant (owner/manager get full access).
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

  @override
  Map<String, dynamic>? get selectedRestaurant {
    for (final r in restaurants) {
      if (r['id'] == selectedRestaurantId) return r;
    }
    return restaurants.isEmpty ? null : restaurants.first;
  }

  Future<void> initialize() async {
    ready = false;
    startupError = null;
    notifyListeners();
    try {
      final status = jsonMap(await api.getJson('/api/v1/setup/status'));
      needsSetup = jsonBool(status, 'needs_setup');
      organizationName = jsonString(status, 'organization_name');
      if (needsSetup) {
        ready = true;
        notifyListeners();
        return;
      }
      final savedPayload = await database.getPrefPayload(_sessionKey);
      String? savedToken;
      if (savedPayload != null) {
        final saved = jsonMap(jsonDecode(savedPayload));
        savedToken = saved['token'] as String?;
        user = saved['user'] is Map ? jsonMap(saved['user']) : null;
      }
      if (savedToken != null && savedToken.isNotEmpty) {
        api.authToken = savedToken;
        token = savedToken;
        try {
          final me = jsonMap(await api.getJson('/api/v1/auth/me'));
          user = me['user'] is Map ? jsonMap(me['user']) : me;
        } on PosApiException catch (error) {
          if (error.statusCode == 401 || error.statusCode == 403) {
            await _clearSession();
          }
        }
      }
      final selected = await database.getPrefPayload(_selectedKey);
      if (selected != null) selectedRestaurantId = selected;
      if (isAuthenticated) {
        await refreshRestaurants(notify: false);
      }
    } on PosApiException catch (error) {
      startupError = error.message;
    } catch (error) {
      startupError = error.toString();
    }
    ready = true;
    notifyListeners();
  }

  Future<void> refreshRestaurants({bool notify = true}) async {
    if (!isAuthenticated) return;
    final data = await api.getJson('/api/v1/restaurants');
    restaurants = jsonMapList(data);
    final selected = restaurants
        .where((r) => r['id'] == selectedRestaurantId)
        .firstOrNull;
    final active = restaurants.where((r) => !jsonBool(r, 'archived')).toList();
    if (selected == null ||
        (jsonBool(selected, 'archived') && active.isNotEmpty)) {
      selectedRestaurantId = active.isNotEmpty
          ? jsonString(active.first, 'id')
          : (restaurants.isNotEmpty
                ? jsonString(restaurants.first, 'id')
                : null);
      await _persistSelected();
    }
    if (notify) notifyListeners();
  }

  @override
  Future<void> selectRestaurant(String id) async {
    selectedRestaurantId = id;
    await _persistSelected();
    notifyListeners();
  }

  Future<void> _persistSelected() async {
    if (selectedRestaurantId != null) {
      await database.setPrefPayload(_selectedKey, selectedRestaurantId!);
    }
  }

  Future<void> completeAuthentication(Map<String, dynamic> response) async {
    token = jsonString(response, 'token');
    user = response['user'] is Map ? jsonMap(response['user']) : null;
    api.authToken = token;
    await database.setPrefPayload(
      _sessionKey,
      jsonEncode({'token': token, 'user': user}),
    );
    needsSetup = false;
    await refreshRestaurants(notify: false);
    notifyListeners();
  }

  Future<void> login(String email, String pin) async {
    final resp = jsonMap(
      await api.postJson(
        '/api/v1/auth/login',
        body: {'email': email.trim(), 'pin': pin},
      ),
    );
    await completeAuthentication(resp);
  }

  Future<void> logout() async {
    try {
      if (isAuthenticated) await api.postJson('/api/v1/auth/logout');
    } on PosApiException {
      // Ignore network errors while logging out locally.
    }
    await _clearSession();
    notifyListeners();
  }

  Future<void> _clearSession() async {
    token = null;
    user = null;
    api.authToken = null;
    await database.removePref(_sessionKey);
    await database.removePref(_selectedKey);
  }
}
