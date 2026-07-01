import '../../../app/routes.dart';
import '../../auth/domain/user_role.dart';

class AppDestination {
  const AppDestination({
    required this.route,
    required this.labelKey,
    required this.icon,
    required this.groupKey,
    required this.roles,
  });

  final String route;
  final String labelKey;
  final int icon;
  final String groupKey;
  final Set<UserRole> roles;
}

const appDestinations = <AppDestination>[
  AppDestination(
    route: AppRoutes.pos,
    labelKey: 'nav.pos',
    icon: 0xe4f7,
    groupKey: 'nav.group.operations',
    roles: {UserRole.cashier, UserRole.manager, UserRole.admin},
  ),
  AppDestination(
    route: AppRoutes.salesHistory,
    labelKey: 'nav.sales_history',
    icon: 0xe57f,
    groupKey: 'nav.group.operations',
    roles: {UserRole.cashier, UserRole.manager, UserRole.admin},
  ),
  AppDestination(
    route: AppRoutes.products,
    labelKey: 'nav.products',
    icon: 0xe318,
    groupKey: 'nav.group.inventory',
    roles: {UserRole.manager, UserRole.admin},
  ),
  AppDestination(
    route: AppRoutes.vegetables,
    labelKey: 'nav.vegetables',
    icon: 0xe57c,
    groupKey: 'nav.group.inventory',
    roles: {UserRole.manager, UserRole.admin},
  ),
  AppDestination(
    route: AppRoutes.categories,
    labelKey: 'nav.categories',
    icon: 0xe148,
    groupKey: 'nav.group.inventory',
    roles: {UserRole.manager, UserRole.admin},
  ),
  AppDestination(
    route: AppRoutes.suppliers,
    labelKey: 'nav.suppliers',
    icon: 0xe570,
    groupKey: 'nav.group.inventory',
    roles: {UserRole.manager, UserRole.admin},
  ),
  AppDestination(
    route: AppRoutes.purchases,
    labelKey: 'nav.purchases',
    icon: 0xe8cc,
    groupKey: 'nav.group.inventory',
    roles: {UserRole.manager, UserRole.admin},
  ),
  AppDestination(
    route: AppRoutes.warehouseReceipts,
    labelKey: 'nav.receipts',
    icon: 0xe8b0,
    groupKey: 'nav.group.inventory',
    roles: {UserRole.manager, UserRole.admin},
  ),
  AppDestination(
    route: AppRoutes.alerts,
    labelKey: 'nav.alerts',
    icon: 0xe002,
    groupKey: 'nav.group.inventory',
    roles: {UserRole.manager, UserRole.admin},
  ),
  AppDestination(
    route: AppRoutes.users,
    labelKey: 'nav.users',
    icon: 0xe7fb,
    groupKey: 'nav.group.administration',
    roles: {UserRole.admin},
  ),
  AppDestination(
    route: AppRoutes.settings,
    labelKey: 'nav.settings',
    icon: 0xe8b8,
    groupKey: 'nav.group.administration',
    roles: {UserRole.admin},
  ),
  AppDestination(
    route: AppRoutes.receiptSetup,
    labelKey: 'nav.receipt_setup',
    icon: 0xe8b0,
    groupKey: 'nav.group.administration',
    roles: {UserRole.admin},
  ),
];
