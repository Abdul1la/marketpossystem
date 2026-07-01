import 'package:flutter/material.dart';

import '../../../l10n/s.dart';
import '../../shared/models/entities.dart';
import '../../shared/presentation/app_scope.dart';
import '../../shared/presentation/widgets/common_widgets.dart';
import '../state/settings_state.dart';
import 'cloud_sync_section.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final state = SettingsState();
  final formKey = GlobalKey<FormState>();
  late TextEditingController marketName;
  late TextEditingController address;
  late TextEditingController phone;
  late TextEditingController receiptFooter;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    final settings = AppScope.of(context).store.settings;
    marketName = TextEditingController(text: settings.marketName);
    address = TextEditingController(text: settings.address);
    phone = TextEditingController(text: settings.phone);
    receiptFooter = TextEditingController(text: settings.receiptFooter);
    _initialized = true;
  }

  @override
  void dispose() {
    marketName.dispose();
    address.dispose();
    phone.dispose();
    receiptFooter.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final s = S.of(context);
    final settings = app.store.settings;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: formKey,
          onChanged: () => state.dirty = true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                s.tr('settings.title'),
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                s.tr('settings.last_update', {
                  'value': formatDateTime(settings.updatedAt),
                }),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: marketName,
                decoration: InputDecoration(
                  labelText: s.tr('settings.market_name'),
                ),
                validator: (v) =>
                    (v ?? '').trim().isEmpty ? s.tr('common.required') : null,
              ),
              const SizedBox(height: 8),
              TextField(
                controller: address,
                decoration: InputDecoration(labelText: s.tr('common.address')),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: phone,
                decoration: InputDecoration(labelText: s.tr('common.phone')),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: receiptFooter,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: s.tr('settings.receipt_footer'),
                ),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: app.localeCode,
                decoration: InputDecoration(
                  labelText: s.tr('settings.language'),
                ),
                items: [
                  DropdownMenuItem(
                    value: 'en',
                    child: Text(s.tr('common.english')),
                  ),
                  DropdownMenuItem(
                    value: 'ar',
                    child: Text(s.tr('common.arabic')),
                  ),
                ],
                onChanged: (value) async {
                  if (value == null || value == app.localeCode) {
                    return;
                  }
                  await app.setLocaleCode(value);
                  if (!mounted) {
                    return;
                  }
                  setState(() {});
                },
              ),
              const SizedBox(height: 16),
              const CloudSyncTile(),
              const Spacer(),
              Row(
                children: [
                  TextButton(
                    onPressed: () async {
                      if (state.dirty &&
                          !await showUnsavedChangesDialog(context)) {
                        return;
                      }
                      if (!context.mounted) {
                        return;
                      }
                      final current = app.store.settings;
                      marketName.text = current.marketName;
                      address.text = current.address;
                      phone.text = current.phone;
                      receiptFooter.text = current.receiptFooter;
                      state.dirty = false;
                    },
                    child: Text(s.tr('common.cancel')),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton(
                    onPressed: () {
                      if (!(formKey.currentState?.validate() ?? false)) return;
                      app.store.updateSettings(
                        marketName: marketName.text.trim(),
                        address: address.text.trim(),
                        phone: phone.text.trim(),
                        receiptFooter: receiptFooter.text.trim(),
                      );
                      app.refresh();
                      state.dirty = false;
                    },
                    child: Text(s.tr('common.save')),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
