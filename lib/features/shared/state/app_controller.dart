import 'package:flutter/widgets.dart';

import '../../../app/routes.dart';
import '../../../l10n/s.dart';
import '../../auth/state/session_controller.dart';
import '../models/entities.dart';
import '../services/permission_service.dart';
import 'mock_store.dart';

class AppController extends ChangeNotifier {
  AppController({
    required this.store,
    required this.session,
    required this.permissionService,
  }) {
    session.addListener(_relay);
  }

  final MockStore store;
  final SessionController session;
  final PermissionService permissionService;

  bool isLoading = false;
  bool isBootstrapping = true;
  String? errorMessage;

  UserEntity? get currentUser => session.currentUser;
  String get activeRoute => session.activeRoute;
  String get globalSearch => session.globalSearch;
  Locale get locale => Locale(session.localeCode);
  String get localeCode => session.localeCode;

  Future<void> bootstrap() async {
    try {
      await session.initializeLocale();
      await store.initializeFromDb();
    } catch (_) {
      errorMessage = S.current.tr('errors.init_db');
    } finally {
      isBootstrapping = false;
      notifyListeners();
    }
  }

  Future<bool> login(String username, String password) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    await Future<void>.delayed(const Duration(milliseconds: 250));
    final user = store.authenticate(username.trim(), password.trim());
    isLoading = false;
    if (user == null) {
      errorMessage = S.current.tr('errors.invalid_credentials');
      notifyListeners();
      return false;
    }
    await session.login(user);
    if (!permissionService.canView(session.activeRoute, user.role)) {
      await session.setRoute(AppRoutes.pos);
    }
    notifyListeners();
    return true;
  }

  Future<void> setRoute(String route) async {
    final user = currentUser;
    if (user == null) return;
    if (!permissionService.canView(route, user.role)) return;
    await session.setRoute(route);
  }

  void setGlobalSearch(String value) => session.setGlobalSearch(value);

  Future<void> setLocaleCode(String value) async {
    await session.setLocaleCode(value);
  }

  void logout() {
    session.logout();
    notifyListeners();
  }

  void refresh() => notifyListeners();

  @override
  void dispose() {
    session.removeListener(_relay);
    super.dispose();
  }

  void _relay() => notifyListeners();
}
