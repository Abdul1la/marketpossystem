import 'package:flutter/material.dart';

import '../../../l10n/s.dart';
import '../../shared/models/entities.dart';
import '../../shared/presentation/app_scope.dart';
import '../../shared/presentation/widgets/common_widgets.dart';

class WarehouseReceiptsPage extends StatefulWidget {
  const WarehouseReceiptsPage({super.key});

  @override
  State<WarehouseReceiptsPage> createState() => _WarehouseReceiptsPageState();
}

class _WarehouseReceiptsPageState extends State<WarehouseReceiptsPage> {
  DateTime selectedDay = DateTime.now();
  DateTime selectedMonth = DateTime(
    DateTime.now().year,
    DateTime.now().month,
    1,
  );

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final s = S.of(context);
    final dailySales =
        app.store.sales
            .where(
              (sale) =>
                  sale.saleDateTime.year == selectedDay.year &&
                  sale.saleDateTime.month == selectedDay.month &&
                  sale.saleDateTime.day == selectedDay.day,
            )
            .toList()
          ..sort((a, b) => b.saleDateTime.compareTo(a.saleDateTime));

    final monthlySales = app.store.sales
        .where(
          (sale) =>
              sale.saleDateTime.year == selectedMonth.year &&
              sale.saleDateTime.month == selectedMonth.month,
        )
        .toList();

    final dailyGross = dailySales.fold<double>(
      0,
      (sum, sale) => sum + sale.totalFinal,
    );
    final dailyReturned = dailySales.fold<double>(
      0,
      (sum, sale) => sum + app.store.returnedAmountForSale(sale.id),
    );
    final dailyNet = dailyGross - dailyReturned;
    final dailyAverage = dailySales.isEmpty ? 0 : dailyNet / dailySales.length;

    final monthlyGross = monthlySales.fold<double>(
      0,
      (sum, sale) => sum + sale.totalFinal,
    );
    final monthlyReturned = monthlySales.fold<double>(
      0,
      (sum, sale) => sum + app.store.returnedAmountForSale(sale.id),
    );
    final monthlyNet = monthlyGross - monthlyReturned;
    final monthlyAverage = monthlySales.isEmpty
        ? 0
        : monthlyNet / monthlySales.length;

    final byDay = <String, List<SaleEntity>>{};
    for (final sale in monthlySales) {
      final key = _dayKey(sale.saleDateTime);
      byDay.putIfAbsent(key, () => []).add(sale);
    }
    final monthlyRows = byDay.entries.toList()
      ..sort((a, b) => b.key.compareTo(a.key));

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      OutlinedButton.icon(
                        onPressed: () async {
                          final selected = await showDatePicker(
                            context: context,
                            firstDate: DateTime(2020),
                            lastDate: DateTime(2100),
                            initialDate: selectedDay,
                          );
                          if (selected != null) {
                            setState(() => selectedDay = selected);
                          }
                        },
                        icon: const Icon(Icons.today_rounded),
                        label: Text(_dayKey(selectedDay)),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        s.tr('receipts.daily'),
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      OutlinedButton.icon(
                        onPressed: () async {
                          final selected = await showDatePicker(
                            context: context,
                            firstDate: DateTime(2020),
                            lastDate: DateTime(2100),
                            initialDate: selectedMonth,
                          );
                          if (selected != null) {
                            setState(
                              () => selectedMonth = DateTime(
                                selected.year,
                                selected.month,
                                1,
                              ),
                            );
                          }
                        },
                        icon: const Icon(Icons.calendar_month_rounded),
                        label: Text(
                          '${selectedMonth.year}-${selectedMonth.month.toString().padLeft(2, '0')}',
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        s.tr('receipts.monthly'),
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 132,
          child: Row(
            children: [
              Expanded(
                child: _ReceiptMetricCard(
                  label: s.tr('receipts.daily_net'),
                  value: formatMoney(dailyNet),
                  detail: s.tr('receipts.invoices_count', {
                    'count': '${dailySales.length}',
                  }),
                  color: const Color(0xFF0F8678),
                  icon: Icons.trending_up_rounded,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ReceiptMetricCard(
                  label: s.tr('receipts.daily_returns'),
                  value: formatMoney(dailyReturned),
                  detail: s.tr('receipts.gross', {
                    'value': formatMoney(dailyGross),
                  }),
                  color: const Color(0xFFC56516),
                  icon: Icons.assignment_return_rounded,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ReceiptMetricCard(
                  label: s.tr('receipts.daily_avg'),
                  value: formatMoney(dailyAverage),
                  detail: s.tr('receipts.net_per_invoice'),
                  color: const Color(0xFF2B6DD8),
                  icon: Icons.shopping_bag_rounded,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ReceiptMetricCard(
                  label: s.tr('receipts.monthly_net'),
                  value: formatMoney(monthlyNet),
                  detail: s.tr('receipts.invoices_count', {
                    'count': '${monthlySales.length}',
                  }),
                  color: const Color(0xFF0F8678),
                  icon: Icons.insights_rounded,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ReceiptMetricCard(
                  label: s.tr('receipts.monthly_returns'),
                  value: formatMoney(monthlyReturned),
                  detail: s.tr('receipts.gross', {
                    'value': formatMoney(monthlyGross),
                  }),
                  color: const Color(0xFFC56516),
                  icon: Icons.restore_page_rounded,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ReceiptMetricCard(
                  label: s.tr('receipts.monthly_avg'),
                  value: formatMoney(monthlyAverage),
                  detail: s.tr('receipts.net_per_invoice'),
                  color: const Color(0xFF2B6DD8),
                  icon: Icons.show_chart_rounded,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: Row(
            children: [
              Expanded(
                child: SectionFrame(
                  title: s.tr('receipts.daily_list'),
                  subtitle: s.tr('receipts.daily_list_subtitle'),
                  trailing: Text(
                    s.tr('receipts.invoices_count', {
                      'count': '${dailySales.length}',
                    }),
                  ),
                  child: dailySales.isEmpty
                      ? EmptyStatePanel(
                          title: s.tr('receipts.no_daily'),
                          message: s.tr('receipts.no_daily_message'),
                          onRetry: () => setState(() {}),
                        )
                      : ListView.separated(
                          itemCount: dailySales.length,
                          separatorBuilder: (context, index) =>
                              const Divider(height: 1),
                          itemBuilder: (context, index) {
                            final sale = dailySales[index];
                            final returned = app.store.returnedAmountForSale(
                              sale.id,
                            );
                            final net = sale.totalFinal - returned;
                            return ListTile(
                              leading: CircleAvatar(
                                backgroundColor: const Color(0xFFEAF7F3),
                                foregroundColor: const Color(0xFF0F7A5F),
                                child: const Icon(Icons.receipt_long_rounded),
                              ),
                              title: Text(
                                sale.invoiceNo,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              subtitle: Text(
                                '${formatDateTime(sale.saleDateTime)}  |  ${app.store.userFullNameById(sale.createdByUserId)}',
                              ),
                              trailing: SizedBox(
                                width: 220,
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      s.tr('receipts.net', {
                                        'value': formatMoney(net),
                                      }),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 15,
                                      ),
                                    ),
                                    Text(
                                      s.tr('receipts.gross_returned', {
                                        'gross': formatMoney(sale.totalFinal),
                                        'returned': formatMoney(returned),
                                      }),
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Color(0xFF5B6C68),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SectionFrame(
                  title: s.tr('receipts.monthly_summary'),
                  subtitle: s.tr('receipts.monthly_summary_subtitle'),
                  trailing: Text(
                    s.tr('receipts.days_count', {
                      'count': '${monthlyRows.length}',
                    }),
                  ),
                  child: monthlyRows.isEmpty
                      ? EmptyStatePanel(
                          title: s.tr('receipts.no_monthly'),
                          message: s.tr('receipts.no_monthly_message'),
                          onRetry: () => setState(() {}),
                        )
                      : ListView.separated(
                          itemCount: monthlyRows.length,
                          separatorBuilder: (context, index) =>
                              const Divider(height: 1),
                          itemBuilder: (context, index) {
                            final entry = monthlyRows[index];
                            final gross = entry.value.fold<double>(
                              0,
                              (sum, sale) => sum + sale.totalFinal,
                            );
                            final returned = entry.value.fold<double>(
                              0,
                              (sum, sale) =>
                                  sum +
                                  app.store.returnedAmountForSale(sale.id),
                            );
                            final net = gross - returned;
                            return ListTile(
                              title: Row(
                                children: [
                                  Text(
                                    entry.key,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  StatusBadge(
                                    label: s.tr('receipts.invoices_count', {
                                      'count': '${entry.value.length}',
                                    }),
                                    color: const Color(0xFF2B6DD8),
                                  ),
                                ],
                              ),
                              subtitle: Text(
                                s.tr('receipts.gross_returned', {
                                  'gross': formatMoney(gross),
                                  'returned': formatMoney(returned),
                                }),
                              ),
                              trailing: Text(
                                formatMoney(net),
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                  color: Color(0xFF0F7A5F),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _dayKey(DateTime value) {
    return '${value.year}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')}';
  }
}

class _ReceiptMetricCard extends StatelessWidget {
  const _ReceiptMetricCard({
    required this.label,
    required this.value,
    required this.detail,
    required this.color,
    required this.icon,
  });

  final String label;
  final String value;
  final String detail;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF304D47),
                    ),
                  ),
                ),
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, size: 18, color: color),
                ),
              ],
            ),
            const Spacer(),
            Text(
              value,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w900,
                color: Color(0xFF16312C),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              detail,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
