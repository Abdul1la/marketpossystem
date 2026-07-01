import '../../../app/routes.dart';
import '../../auth/domain/user_role.dart';

class PermissionService {
  const PermissionService();

  bool canView(String route, UserRole role) {
    switch (role) {
      case UserRole.cashier:
        return route == AppRoutes.pos || route == AppRoutes.salesHistory;
      case UserRole.manager:
        return route != AppRoutes.users && route != AppRoutes.settings;
      case UserRole.admin:
        return true;
    }
  }

  bool canPerform(String action, UserRole role) {
    if (action == 'void_sale' || action == 'cancel_purchase') {
      return role == UserRole.admin || role == UserRole.manager;
    }
    if (action == 'return_sale_items') {
      return role == UserRole.admin || role == UserRole.manager;
    }
    if (action == 'manage_users' || action == 'manage_settings') {
      return role == UserRole.admin;
    }
    return true;
  }
}
