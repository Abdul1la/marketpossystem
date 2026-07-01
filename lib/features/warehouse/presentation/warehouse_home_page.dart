import 'package:flutter/material.dart';

import '../../../l10n/s.dart';
import '../../shared/presentation/widgets/kpi_card.dart';

class WarehouseHomePage extends StatelessWidget {
  const WarehouseHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Column(
      children: [
        SizedBox(
          height: 160,
          child: Row(
            children: [
              Expanded(
                child: KpiCard(
                  label: s.tr('products.title'),
                  value: '1,284',
                  delta: s.tr('warehouse.low_stock_count', {'count': '42'}),
                  icon: Icons.inventory_2_rounded,
                  color: const Color(0xFF0E8A78),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: KpiCard(
                  label: s.tr('warehouse.purchase_orders'),
                  value: '17',
                  delta: s.tr('warehouse.pending_count', {'count': '3'}),
                  icon: Icons.local_shipping_rounded,
                  color: const Color(0xFF1A75C2),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: KpiCard(
                  label: s.tr('warehouse.stock_value'),
                  value: 'IQD 98,420',
                  delta: '+4.8%',
                  icon: Icons.account_balance_wallet_rounded,
                  color: const Color(0xFF9C5F24),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        s.tr('alerts.title'),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Spacer(),
                      SizedBox(
                        width: 240,
                        child: TextField(
                          decoration: InputDecoration(
                            hintText: s.tr('products.search_hint'),
                            prefixIcon: const Icon(Icons.search),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: SingleChildScrollView(
                        child: DataTable(
                          headingRowColor: WidgetStateProperty.all(
                            const Color(0xFFE9F3EF),
                          ),
                          columns: [
                            DataColumn(label: Text(s.tr('common.product'))),
                            DataColumn(label: Text(s.tr('products.barcode'))),
                            DataColumn(label: Text(s.tr('common.qty'))),
                            DataColumn(label: Text(s.tr('products.min'))),
                            DataColumn(label: Text(s.tr('common.status'))),
                          ],
                          rows: List.generate(
                            12,
                            (index) => DataRow(
                              cells: [
                                DataCell(
                                  Text(
                                    '${s.tr('common.product')} ${index + 1}',
                                  ),
                                ),
                                DataCell(Text('88010${index + 200}')),
                                DataCell(Text('${index % 4 + 1}')),
                                const DataCell(Text('8')),
                                const DataCell(_StockBadge()),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _StockBadge extends StatelessWidget {
  const _StockBadge();

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFFFE5D0),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        s.tr('common.low_stock'),
        style: const TextStyle(
          color: Color(0xFFA34800),
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
