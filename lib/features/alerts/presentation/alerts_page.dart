import 'dart:io';

import 'package:flutter/material.dart';

import '../../../l10n/s.dart';
import '../../shared/models/entities.dart';
import '../../shared/presentation/app_scope.dart';
import '../../shared/presentation/widgets/common_widgets.dart';
import '../state/alerts_state.dart';

class AlertsPage extends StatefulWidget {
  const AlertsPage({super.key});

  @override
  State<AlertsPage> createState() => _AlertsPageState();
}

class _AlertsPageState extends State<AlertsPage> {
  final state = AlertsState();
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
    final rows = app.store.alerts
        .where(
          (a) =>
              (state.showResolved || !a.isResolved) &&
              (state.query.isEmpty ||
                  app.store
                      .productNameById(a.productId)
                      .toLowerCase()
                      .contains(state.query.toLowerCase()) ||
                  a.message.toLowerCase().contains(state.query.toLowerCase())),
        )
        .toList();

    return SectionFrame(
      title: s.tr('alerts.title'),
      subtitle: s.tr('alerts.subtitle'),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          DenseSearchField(
            controller: searchController,
            hint: s.tr('alerts.search_hint'),
            onChanged: (value) => setState(() => state.query = value),
          ),
          const SizedBox(width: 8),
          FilterChip(
            selected: state.showResolved,
            onSelected: (value) => setState(() => state.showResolved = value),
            label: Text(s.tr('common.show_resolved')),
          ),
        ],
      ),
      child: rows.isEmpty
          ? EmptyStatePanel(
              title: s.tr('alerts.no_alerts'),
              message: s.tr('alerts.no_alerts_message'),
              onRetry: () => setState(() {}),
            )
          : SingleChildScrollView(
              child: PaginatedDataTable(
                rowsPerPage: 8,
                columns: [
                  DataColumn(label: Text(s.tr('common.product'))),
                  DataColumn(label: Text(s.tr('common.type'))),
                  DataColumn(label: Text(s.tr('common.message'))),
                  DataColumn(label: Text(s.tr('common.created'))),
                  DataColumn(label: Text(s.tr('common.resolved'))),
                  DataColumn(label: Text(s.tr('common.actions'))),
                ],
                source: _AlertsDataSource(
                  s: s,
                  app: app,
                  rows: rows,
                  onToggle: (id, resolved) {
                    app.store.resolveAlert(id, resolved);
                    app.refresh();
                    setState(() {});
                  },
                ),
              ),
            ),
    );
  }
}

class _AlertsDataSource extends DataTableSource {
  _AlertsDataSource({
    required this.s,
    required this.app,
    required this.rows,
    required this.onToggle,
  });

  final S s;
  final dynamic app;
  final List<dynamic> rows;
  final void Function(int id, bool resolved) onToggle;

  @override
  DataRow? getRow(int index) {
    if (index >= rows.length) return null;
    final item = rows[index];
    final product = app.store.products.firstWhere(
      (p) => p.id == item.productId,
      orElse: () => ProductEntity(
        id: 0,
        name: s.tr('alerts.unknown_product'),
        purchasePrice: 0,
        salePrice: 0,
        currentQty: 0,
        minQty: 0,
      ),
    );
    return DataRow.byIndex(
      index: index,
      cells: [
        DataCell(
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox.square(
                  dimension: 34,
                  child: product.imagePath == null || product.imagePath!.isEmpty
                      ? const DecoratedBox(
                          decoration: BoxDecoration(color: Color(0xFFE6EEEB)),
                          child: Icon(
                            Icons.inventory_2_outlined,
                            size: 18,
                            color: Color(0xFF6F8680),
                          ),
                        )
                      : Image.file(
                          File(product.imagePath!),
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              const DecoratedBox(
                                decoration: BoxDecoration(
                                  color: Color(0xFFE6EEEB),
                                ),
                                child: Icon(
                                  Icons.broken_image_outlined,
                                  size: 18,
                                  color: Color(0xFF6F8680),
                                ),
                              ),
                        ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  product.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
        DataCell(Text(s.alertTypeLabel(item.alertType))),
        DataCell(Text(item.message)),
        DataCell(Text(formatDateTime(item.createdAt))),
        DataCell(
          item.resolvedAt == null
              ? const Text('-')
              : Text(formatDateTime(item.resolvedAt!)),
        ),
        DataCell(
          Switch(
            value: item.isResolved,
            onChanged: (value) => onToggle(item.id, value),
          ),
        ),
      ],
    );
  }

  @override
  bool get isRowCountApproximate => false;

  @override
  int get rowCount => rows.length;

  @override
  int get selectedRowCount => 0;
}
