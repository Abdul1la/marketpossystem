import 'package:flutter/material.dart';

import '../../../l10n/s.dart';
import '../../shared/presentation/app_scope.dart';
import '../../shared/presentation/widgets/common_widgets.dart';
import '../state/categories_state.dart';

class CategoriesPage extends StatefulWidget {
  const CategoriesPage({super.key});

  @override
  State<CategoriesPage> createState() => _CategoriesPageState();
}

class _CategoriesPageState extends State<CategoriesPage> {
  final state = CategoriesState();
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
    final rows = app.store.categories
        .where(
          (c) =>
              (state.showInactive || c.isActive) &&
              c.name.toLowerCase().contains(state.query.toLowerCase()),
        )
        .toList();

    return SectionFrame(
      title: s.tr('categories.title'),
      subtitle: s.tr('categories.subtitle'),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          DenseSearchField(
            controller: searchController,
            hint: s.tr('categories.search_hint'),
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
              await _showCategoryForm(context);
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
              title: s.tr('categories.no_categories'),
              message: s.tr('categories.no_categories_message'),
              onRetry: () => setState(() {}),
            )
          : SingleChildScrollView(
              child: PaginatedDataTable(
                rowsPerPage: 8,
                columns: [
                  DataColumn(label: Text(s.tr('common.name'))),
                  DataColumn(label: Text(s.tr('categories.description'))),
                  DataColumn(label: Text(s.tr('common.status'))),
                  DataColumn(label: Text(s.tr('common.actions'))),
                ],
                source: _CategoriesDataSource(
                  s: s,
                  categories: rows,
                  onEdit: (id, name, description, isActive) async {
                    await _showCategoryForm(
                      context,
                      id: id,
                      name: name,
                      description: description,
                      isActive: isActive,
                    );
                    if (!mounted) return;
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (mounted) setState(() {});
                    });
                  },
                  onDelete: (id, name) async {
                    final confirm = await showDeleteConfirmDialog(
                      context,
                      title: s.tr('categories.delete_title'),
                      message: s.tr('categories.delete_message', {
                        'name': name,
                      }),
                    );
                    if (!confirm || !context.mounted) return;
                    final error = await app.store.deleteCategory(id);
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
                          SnackBar(content: Text(s.tr('categories.deleted'))),
                        );
                      }
                    });
                  },
                ),
              ),
            ),
    );
  }

  Future<void> _showCategoryForm(
    BuildContext context, {
    int? id,
    String name = '',
    String description = '',
    bool isActive = true,
  }) async {
    final app = AppScope.of(context);
    final s = S.of(context);
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: name);
    final descController = TextEditingController(text: description);
    var active = isActive;

    await showDialog<void>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setLocalState) => AlertDialog(
          title: Text(
            id == null ? s.tr('categories.create') : s.tr('categories.edit'),
          ),
          content: SizedBox(
            width: 520,
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nameController,
                    decoration: InputDecoration(
                      labelText: '${s.tr('common.name')} *',
                    ),
                    validator: (v) => (v ?? '').trim().isEmpty
                        ? s.tr('common.required')
                        : null,
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: descController,
                    maxLines: 2,
                    decoration: InputDecoration(
                      labelText: s.tr('categories.description'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    value: active,
                    title: Text(s.tr('common.active')),
                    onChanged: (value) => setLocalState(() => active = value),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(s.tr('common.cancel')),
            ),
            OutlinedButton(
              onPressed: () {
                if (!(formKey.currentState?.validate() ?? false)) return;
                app.store.upsertCategory(
                  id: id,
                  name: nameController.text,
                  description: descController.text,
                  isActive: active,
                );
                nameController.clear();
                descController.clear();
              },
              child: Text(s.tr('common.save_and_new')),
            ),
            FilledButton(
              onPressed: () {
                if (!(formKey.currentState?.validate() ?? false)) return;
                app.store.upsertCategory(
                  id: id,
                  name: nameController.text,
                  description: descController.text,
                  isActive: active,
                );
                Navigator.pop(context);
              },
              child: Text(
                id == null ? s.tr('common.create') : s.tr('common.save'),
              ),
            ),
          ],
        ),
      ),
    );
    nameController.dispose();
    descController.dispose();
  }
}

class _CategoriesDataSource extends DataTableSource {
  _CategoriesDataSource({
    required this.s,
    required this.categories,
    required this.onEdit,
    required this.onDelete,
  });

  final S s;
  final List<dynamic> categories;
  final Future<void> Function(int, String, String, bool) onEdit;
  final Future<void> Function(int, String) onDelete;

  @override
  DataRow? getRow(int index) {
    if (index >= categories.length) return null;
    final item = categories[index];
    return DataRow.byIndex(
      index: index,
      cells: [
        DataCell(Text(item.name)),
        DataCell(Text(item.description)),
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
                onPressed: () =>
                    onEdit(item.id, item.name, item.description, item.isActive),
                icon: const Icon(Icons.edit_rounded, size: 20),
              ),
              IconButton(
                onPressed: () => onDelete(item.id, item.name),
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
  int get rowCount => categories.length;

  @override
  int get selectedRowCount => 0;
}
