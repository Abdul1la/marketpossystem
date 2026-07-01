import 'package:flutter/material.dart';

import '../../../l10n/s.dart';
import '../../shared/models/entities.dart';
import '../../shared/presentation/app_scope.dart';
import '../../shared/presentation/widgets/common_widgets.dart';
import '../state/suppliers_state.dart';

class SuppliersPage extends StatefulWidget {
  const SuppliersPage({super.key});

  @override
  State<SuppliersPage> createState() => _SuppliersPageState();
}

class _SuppliersPageState extends State<SuppliersPage> {
  final state = SuppliersState();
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
    final rows = app.store.suppliers
        .where(
          (s) =>
              (state.showInactive || s.isActive) &&
              s.name.toLowerCase().contains(state.query.toLowerCase()),
        )
        .toList();

    return SectionFrame(
      title: s.tr('suppliers.title'),
      subtitle: s.tr('suppliers.subtitle'),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          DenseSearchField(
            controller: searchController,
            hint: s.tr('suppliers.search_hint'),
            onChanged: (value) => setState(() => state.query = value),
          ),
          const SizedBox(width: 8),
          FilterChip(
            selected: state.showInactive,
            onSelected: (value) => setState(() => state.showInactive = value),
            label: Text(s.tr('common.show_inactive')),
          ),
          const SizedBox(width: 8),
          OutlinedButton.icon(
            onPressed: () async {
              await _showSupplierForm(context);
              if (!mounted) return;
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) setState(() {});
              });
            },
            icon: const Icon(Icons.add_rounded),
            label: Text(s.tr('common.create')),
          ),
        ],
      ),
      child: rows.isEmpty
          ? EmptyStatePanel(
              title: s.tr('suppliers.no_suppliers'),
              message: s.tr('suppliers.no_suppliers_message'),
              onRetry: () => setState(() {}),
            )
          : SingleChildScrollView(
              child: PaginatedDataTable(
                rowsPerPage: 8,
                columns: [
                  DataColumn(label: Text(s.tr('common.name'))),
                  DataColumn(label: Text(s.tr('common.phone'))),
                  DataColumn(label: Text(s.tr('common.address'))),
                  DataColumn(label: Text(s.tr('common.status'))),
                  DataColumn(label: Text(s.tr('common.actions'))),
                ],
                source: _SuppliersDataSource(
                  s: s,
                  suppliers: rows,
                  onEdit: (supplier) async {
                    await _showSupplierForm(context, existing: supplier);
                    if (!mounted) return;
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (mounted) setState(() {});
                    });
                  },
                  onDelete: (supplier) async {
                    final confirm = await showDeleteConfirmDialog(
                      context,
                      title: s.tr('suppliers.delete_title'),
                      message: s.tr('suppliers.delete_message', {
                        'name': supplier.name,
                      }),
                    );
                    if (!confirm || !context.mounted) return;
                    final error = await app.store.deleteSupplier(supplier.id);
                    if (!context.mounted) return;
                    if (error != null) {
                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(SnackBar(content: Text(error)));
                      return;
                    }
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (mounted) {
                        app.refresh();
                        setState(() {});
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(s.tr('suppliers.deleted'))),
                        );
                      }
                    });
                  },
                ),
              ),
            ),
    );
  }

  Future<void> _showSupplierForm(
    BuildContext context, {
    SupplierEntity? existing,
  }) async {
    final app = AppScope.of(context);
    final s = S.of(context);
    final formKey = GlobalKey<FormState>();
    final name = TextEditingController(text: existing?.name ?? '');
    final phone = TextEditingController(text: existing?.phone ?? '');
    final address = TextEditingController(text: existing?.address ?? '');
    final notes = TextEditingController(text: existing?.notes ?? '');
    var isActive = existing?.isActive ?? true;
    var dirty = false;

    await showDialog<void>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setLocalState) => AlertDialog(
          title: Text(
            existing == null
                ? s.tr('suppliers.create')
                : s.tr('suppliers.edit'),
          ),
          content: SizedBox(
            width: 560,
            child: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    TextFormField(
                      controller: name,
                      decoration: InputDecoration(
                        labelText: '${s.tr('common.name')} *',
                      ),
                      validator: (v) => (v ?? '').trim().isEmpty
                          ? s.tr('common.required')
                          : null,
                      onChanged: (_) => dirty = true,
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: phone,
                      decoration: InputDecoration(
                        labelText: s.tr('common.phone'),
                      ),
                      onChanged: (_) => dirty = true,
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: address,
                      decoration: InputDecoration(
                        labelText: s.tr('common.address'),
                      ),
                      onChanged: (_) => dirty = true,
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: notes,
                      maxLines: 3,
                      decoration: InputDecoration(
                        labelText: s.tr('common.notes'),
                      ),
                      onChanged: (_) => dirty = true,
                    ),
                    SwitchListTile(
                      value: isActive,
                      title: Text(s.tr('common.active')),
                      onChanged: (value) {
                        dirty = true;
                        setLocalState(() => isActive = value);
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () async {
                if (!dirty || await showUnsavedChangesDialog(context)) {
                  if (context.mounted) Navigator.pop(context);
                }
              },
              child: Text(s.tr('common.cancel')),
            ),
            OutlinedButton(
              onPressed: () {
                if (!(formKey.currentState?.validate() ?? false)) return;
                app.store.upsertSupplier(
                  SupplierFormModel(
                    id: existing?.id,
                    name: name.text,
                    phone: phone.text,
                    address: address.text,
                    notes: notes.text,
                    isActive: isActive,
                  ),
                );
                name.clear();
                phone.clear();
                address.clear();
                notes.clear();
                dirty = false;
              },
              child: Text(s.tr('common.save_and_new')),
            ),
            FilledButton(
              onPressed: () {
                if (!(formKey.currentState?.validate() ?? false)) return;
                app.store.upsertSupplier(
                  SupplierFormModel(
                    id: existing?.id,
                    name: name.text,
                    phone: phone.text,
                    address: address.text,
                    notes: notes.text,
                    isActive: isActive,
                  ),
                );
                Navigator.pop(context);
              },
              child: Text(
                existing == null ? s.tr('common.create') : s.tr('common.save'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SuppliersDataSource extends DataTableSource {
  _SuppliersDataSource({
    required this.s,
    required this.suppliers,
    required this.onEdit,
    required this.onDelete,
  });

  final S s;
  final List<SupplierEntity> suppliers;
  final ValueChanged<SupplierEntity> onEdit;
  final ValueChanged<SupplierEntity> onDelete;

  @override
  DataRow? getRow(int index) {
    if (index >= suppliers.length) return null;
    final item = suppliers[index];
    return DataRow.byIndex(
      index: index,
      cells: [
        DataCell(Text(item.name)),
        DataCell(Text(item.phone)),
        DataCell(Text(item.address)),
        DataCell(
          StatusBadge(
            label: item.isActive
                ? s.tr('common.active')
                : s.tr('common.inactive'),
            color: item.isActive
                ? const Color(0xFF0F7A5F)
                : const Color(0xFF757575),
          ),
        ),
        DataCell(
          Row(
            children: [
              IconButton(
                onPressed: () => onEdit(item),
                icon: const Icon(Icons.edit_rounded, size: 20),
              ),
              IconButton(
                onPressed: () => onDelete(item),
                icon: const Icon(Icons.delete_outline_rounded, size: 20),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  bool get isRowCountApproximate => false;

  @override
  int get rowCount => suppliers.length;

  @override
  int get selectedRowCount => 0;
}
