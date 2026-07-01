import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../app/routes.dart';
import '../../shared/models/entities.dart';

class SessionController extends ChangeNotifier {
  UserEntity? currentUser;
  String activeRoute = AppRoutes.login;
  String globalSearch = '';
  String localeCode = 'en';

  Future<void> initializeLocale() async {
    final prefs = await _safePrefs();
    localeCode = prefs?.getString(_localeCodeKey) ?? 'en';
  }

  Future<void> restore(UserEntity user) async {
    currentUser = user;
    final prefs = await _safePrefs();
    final lastRoute = prefs?.getString(_lastRouteKey(user.id));
    activeRoute = lastRoute ?? AppRoutes.pos;
    notifyListeners();
  }

  Future<void> login(UserEntity user) async {
    currentUser = user;
    final prefs = await _safePrefs();
    activeRoute = prefs?.getString(_lastRouteKey(user.id)) ?? AppRoutes.pos;
    notifyListeners();
  }

  Future<void> setRoute(String route) async {
    activeRoute = route;
    final user = currentUser;
    if (user != null) {
      final prefs = await _safePrefs();
      await prefs?.setString(_lastRouteKey(user.id), route);
    }
    notifyListeners();
  }

  void setGlobalSearch(String value) {
    globalSearch = value;
    notifyListeners();
  }

  void logout() {
    currentUser = null;
    activeRoute = AppRoutes.login;
    globalSearch = '';
    notifyListeners();
  }

  Future<void> setLocaleCode(String value) async {
    localeCode = value;
    final prefs = await _safePrefs();
    await prefs?.setString(_localeCodeKey, value);
    notifyListeners();
  }

  String _lastRouteKey(int userId) => 'last_route_$userId';
  static const _localeCodeKey = 'locale_code';

  Future<SharedPreferences?> _safePrefs() async {
    try {
      return await SharedPreferences.getInstance().timeout(
        const Duration(seconds: 2),
      );
    } catch (_) {
      return null;
    }
  }
}
