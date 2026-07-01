import 'package:flutter/material.dart';

import '../../../app/routes.dart';
import '../../../l10n/s.dart';
import '../../alerts/presentation/alerts_page.dart';
import '../../auth/presentation/login_page.dart';
import '../../settings/presentation/settings_page.dart';
import '../../settings/presentation/receipt_setup_page.dart';
import '../../shared/presentation/app_scope.dart';
import '../../users/presentation/users_page.dart';
import '../../warehouse/presentation/categories_page.dart';
import '../../warehouse/presentation/products_page.dart';
import '../../warehouse/presentation/purchases_page.dart';
import '../../warehouse/presentation/suppliers_page.dart';
import '../../warehouse/presentation/vegetables_page.dart';
import '../../warehouse/presentation/warehouse_receipts_page.dart';
import '../../pos/presentation/pos_page.dart';
import '../../sales/presentation/sales_history_page.dart';
import '../domain/app_destination.dart';

class AppShell extends StatelessWidget {
  const AppShell({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final s = S.of(context);
    if (app.isBootstrapping) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2.4),
              ),
              SizedBox(height: 10),
              Text(s.tr('shell.initializing_db')),
            ],
          ),
        ),
      );
    }
    final user = app.currentUser;
    if (user == null) return const LoginPage();

    final availableDestinations = appDestinations
        .where((d) => d.roles.contains(user.role))
        .toList();
    final activeRoute =
        availableDestinations.any((d) => d.route == app.activeRoute)
        ? app.activeRoute
        : AppRoutes.pos;

    final groups = <String, List<AppDestination>>{};
    for (final destination in availableDestinations) {
      groups.putIfAbsent(destination.groupKey, () => []);
      groups[destination.groupKey]!.add(destination);
    }

    return Scaffold(
      body: SafeArea(
        child: Row(
          children: [
            Container(
              width: 250,
              padding: const EdgeInsets.all(14),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFF1E293B),
                    Color(0xFF0F172A),
                  ], // Midnight Blue / Slate
                ),
                borderRadius: BorderRadius.only(
                  topRight: Radius.circular(22),
                  bottomRight: Radius.circular(22),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 15,
                    offset: Offset(4, 0),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(
                        0xFF334155,
                      ), // Lighter slate for header card
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: const Color(0xFF0D7B72), // Teal accent
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.storefront_rounded,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                s.tr('shell.brand'),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.titleLarge
                                    ?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                              Text(
                                s.roleLabel(user.role),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Color(0xFF94A3B8),
                                ), // Slate 400
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: ListView(
                      children: groups.entries.map((entry) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 6,
                                ),
                                child: Text(
                                  s.tr(entry.key),
                                  style: const TextStyle(
                                    color: Color(0xFF64748B), // Slate 500
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12,
                                    letterSpacing: 0.8,
                                  ),
                                ),
                              ),
                              ...entry.value.map((item) {
                                final selected = item.route == activeRoute;
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 4),
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(12),
                                    onTap: () => app.setRoute(item.route),
                                    child: Ink(
                                      height: 46,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                      ),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(12),
                                        color: selected
                                            ? const Color(
                                                0xFF334155,
                                              ) // Selected background
                                            : Colors.transparent,
                                        border: selected
                                            ? Border.all(
                                                color: const Color(0xFF0D7B72),
                                              ) // Teal border
                                            : null,
                                      ),
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 30,
                                            height: 30,
                                            decoration: BoxDecoration(
                                              color: selected
                                                  ? const Color(
                                                      0xFF0D7B72,
                                                    ) // Teal accent
                                                  : const Color(0xFF1E293B),
                                              borderRadius:
                                                  BorderRadius.circular(9),
                                            ),
                                            child: Icon(
                                              IconData(
                                                item.icon,
                                                fontFamily: 'MaterialIcons',
                                              ),
                                              color: selected
                                                  ? Colors.white
                                                  : const Color(
                                                      0xFF94A3B8,
                                                    ), // Slate 400
                                              size: 18,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              s.tr(item.labelKey),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                color: selected
                                                    ? Colors.white
                                                    : const Color(
                                                        0xFFCBD5E1,
                                                      ), // Slate 300
                                                fontWeight: selected
                                                    ? FontWeight.w700
                                                    : FontWeight.w500,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              }),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: app.logout,
                    icon: const Icon(Icons.logout_rounded),
                    label: Text(s.tr('shell.logout')),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFCBD5E1), // Slate 300
                      side: const BorderSide(
                        color: Color(0xFF475569),
                      ), // Slate 600
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _TopBar(activeRoute: activeRoute),
                    const SizedBox(height: 12),
                    Expanded(child: _buildPage(activeRoute)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPage(String route) {
    switch (route) {
      case AppRoutes.pos:
        return const PosPage();
      case AppRoutes.salesHistory:
        return const SalesHistoryPage();
      case AppRoutes.products:
        return const ProductsPage();
      case AppRoutes.vegetables:
        return const VegetablesPage();
      case AppRoutes.categories:
        return const CategoriesPage();
      case AppRoutes.suppliers:
        return const SuppliersPage();
      case AppRoutes.purchases:
        return const PurchasesPage();
      case AppRoutes.warehouseReceipts:
        return const WarehouseReceiptsPage();
      case AppRoutes.alerts:
        return const AlertsPage();
      case AppRoutes.users:
        return const UsersPage();
      case AppRoutes.settings:
        return const SettingsPage();
      case AppRoutes.receiptSetup:
        return const ReceiptSetupPage();
      default:
        return const PosPage();
    }
  }
}

class _TopBar extends StatefulWidget {
  const _TopBar({required this.activeRoute});

  final String activeRoute;

  @override
  State<_TopBar> createState() => _TopBarState();
}

class _TopBarState extends State<_TopBar> {
  final searchController = TextEditingController();

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final s = S.of(context);
    final title = appDestinations
        .firstWhere(
          (d) => d.route == widget.activeRoute,
          orElse: () => appDestinations[0],
        )
        .labelKey;
    final titleText = s.tr(title);
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 1200;
        final controls = Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFD9F1EA),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.offline_bolt_rounded,
                    size: 16,
                    color: Color(0xFF145C50),
                  ),
                  SizedBox(width: 6),
                  Text(s.tr('shell.local_offline_mode')),
                ],
              ),
            ),
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF9FCFB),
                borderRadius: BorderRadius.circular(14),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x14000000),
                    blurRadius: 12,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: SizedBox(
                width: compact ? 220 : 260,
                child: TextField(
                  controller: searchController,
                  decoration: InputDecoration(
                    hintText: s.tr('shell.global_search'),
                    prefixIcon: const Icon(Icons.search_rounded),
                  ),
                  onChanged: app.setGlobalSearch,
                ),
              ),
            ),
            OutlinedButton.icon(
              onPressed: () => app.setRoute(AppRoutes.pos),
              icon: const Icon(Icons.point_of_sale_rounded),
              label: Text(s.tr('nav.pos')),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFF38A693)),
                foregroundColor: const Color(0xFF0D675C),
              ),
            ),
            OutlinedButton.icon(
              onPressed: () => app.setRoute(AppRoutes.products),
              icon: const Icon(Icons.warehouse_rounded),
              label: Text(s.tr('topbar.warehouse')),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFFDA944F)),
                foregroundColor: const Color(0xFF8F561E),
              ),
            ),
          ],
        );

        if (compact) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                titleText,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(s.tr('shell.home_prefix', {'title': titleText})),
              const SizedBox(height: 8),
              controls,
            ],
          );
        }

        return Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    titleText,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(s.tr('shell.home_prefix', {'title': titleText})),
                ],
              ),
            ),
            controls,
          ],
        );
      },
    );
  }
}
