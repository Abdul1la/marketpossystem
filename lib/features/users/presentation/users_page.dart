import 'package:flutter/material.dart';

import '../../../l10n/s.dart';
import '../../auth/domain/user_role.dart';
import '../../shared/presentation/app_scope.dart';
import '../../shared/presentation/widgets/common_widgets.dart';
import '../state/users_state.dart';

class UsersPage extends StatefulWidget {
  const UsersPage({super.key});

  @override
  State<UsersPage> createState() => _UsersPageState();
}

class _UsersPageState extends State<UsersPage> {
  final state = UsersState();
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
    final rows = app.store.users
        .where(
          (u) =>
              (state.showInactive || u.isActive) &&
              (u.fullName.toLowerCase().contains(state.query.toLowerCase()) ||
                  u.username.toLowerCase().contains(state.query.toLowerCase())),
        )
        .toList();

    return SectionFrame(
      title: s.tr('users.title'),
      subtitle: s.tr('users.subtitle'),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          DenseSearchField(
            controller: searchController,
            hint: s.tr('users.search_hint'),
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
              await _showUserForm(context);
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
              title: s.tr('users.no_users'),
              message: s.tr('users.no_users_message'),
              onRetry: () => setState(() {}),
            )
          : SingleChildScrollView(
              child: PaginatedDataTable(
                rowsPerPage: 8,
                columns: [
                  DataColumn(label: Text(s.tr('common.full_name'))),
                  DataColumn(label: Text(s.tr('common.username'))),
                  DataColumn(label: Text(s.tr('common.role'))),
                  DataColumn(label: Text(s.tr('common.status'))),
                  DataColumn(label: Text(s.tr('common.actions'))),
                ],
                source: _UsersDataSource(
                  s: s,
                  users: rows,
                  onEdit: (u) async {
                    await _showUserForm(context, existing: u);
                    if (!mounted) return;
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (mounted) setState(() {});
                    });
                  },
                  onDelete: (u) async {
                    final confirm = await showDeleteConfirmDialog(
                      context,
                      title: s.tr('users.delete_user'),
                      message: s.tr('users.delete_user_message', {
                        'username': u.username,
                      }),
                    );
                    if (!confirm || !context.mounted) return;
                    final error = await app.store.deleteUser(u.id);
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
                          SnackBar(content: Text(s.tr('users.deleted'))),
                        );
                      }
                    });
                  },
                ),
              ),
            ),
    );
  }

  Future<void> _showUserForm(BuildContext context, {dynamic existing}) async {
    final app = AppScope.of(context);
    final s = S.of(context);
    final formKey = GlobalKey<FormState>();
    final fullName = TextEditingController(text: existing?.fullName ?? '');
    final username = TextEditingController(text: existing?.username ?? '');
    final password = TextEditingController();
    var role = existing?.role ?? UserRole.cashier;
    var isActive = existing?.isActive ?? true;
    var dirty = false;

    await showDialog<void>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setLocalState) => AlertDialog(
          title: Text(
            existing == null
                ? s.tr('users.create_user')
                : s.tr('users.edit_user'),
          ),
          content: SizedBox(
            width: 560,
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: fullName,
                    decoration: InputDecoration(
                      labelText: '${s.tr('common.full_name')} *',
                    ),
                    validator: (v) => (v ?? '').trim().isEmpty
                        ? s.tr('common.required')
                        : null,
                    onChanged: (_) => dirty = true,
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: username,
                    decoration: InputDecoration(
                      labelText: '${s.tr('common.username')} *',
                    ),
                    validator: (v) => (v ?? '').trim().isEmpty
                        ? s.tr('common.required')
                        : null,
                    onChanged: (_) => dirty = true,
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: password,
                    obscureText: true,
                    decoration: InputDecoration(
                      labelText: existing == null
                          ? s.tr('users.password_required')
                          : s.tr('users.password_keep'),
                    ),
                    validator: (v) {
                      if (existing == null && (v ?? '').isEmpty) {
                        return s.tr('common.required');
                      }
                      return null;
                    },
                    onChanged: (_) => dirty = true,
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<UserRole>(
                    initialValue: role,
                    decoration: InputDecoration(
                      labelText: '${s.tr('common.role')} *',
                    ),
                    items: UserRole.values
                        .map(
                          (r) => DropdownMenuItem(
                            value: r,
                            child: Text(s.roleLabel(r)),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      dirty = true;
                      setLocalState(() => role = value ?? UserRole.cashier);
                    },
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
                final uniqueError = app.store.validateUniqueUsername(
                  username.text,
                  excludeId: existing?.id,
                );
                if (uniqueError != null) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text(uniqueError)));
                  return;
                }
                app.store.upsertUser(
                  fullName: fullName.text,
                  username: username.text,
                  password: password.text,
                  role: role,
                  isActive: isActive,
                );
                fullName.clear();
                username.clear();
                password.clear();
                dirty = false;
              },
              child: Text(s.tr('common.save_and_new')),
            ),
            FilledButton(
              onPressed: () {
                if (!(formKey.currentState?.validate() ?? false)) return;
                final uniqueError = app.store.validateUniqueUsername(
                  username.text,
                  excludeId: existing?.id,
                );
                if (uniqueError != null) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text(uniqueError)));
                  return;
                }
                app.store.upsertUser(
                  id: existing?.id,
                  fullName: fullName.text,
                  username: username.text,
                  password: password.text,
                  role: role,
                  isActive: isActive,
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

class _UsersDataSource extends DataTableSource {
  _UsersDataSource({
    required this.s,
    required this.users,
    required this.onEdit,
    required this.onDelete,
  });

  final S s;
  final List<dynamic> users;
  final ValueChanged<dynamic> onEdit;
  final ValueChanged<dynamic> onDelete;

  @override
  DataRow? getRow(int index) {
    if (index >= users.length) return null;
    final user = users[index];
    return DataRow.byIndex(
      index: index,
      cells: [
        DataCell(Text(user.fullName)),
        DataCell(Text(user.username)),
        DataCell(Text(s.roleLabel(user.role))),
        DataCell(
          StatusBadge(
            label: user.isActive
                ? s.tr('common.active')
                : s.tr('common.inactive'),
            color: user.isActive
                ? const Color(0xFF0F7A5F)
                : const Color(0xFF757575),
          ),
        ),
        DataCell(
          Row(
            children: [
              IconButton(
                onPressed: () => onEdit(user),
                icon: const Icon(Icons.edit_rounded, size: 20),
              ),
              IconButton(
                onPressed: () => onDelete(user),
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
  int get rowCount => users.length;

  @override
  int get selectedRowCount => 0;
}
