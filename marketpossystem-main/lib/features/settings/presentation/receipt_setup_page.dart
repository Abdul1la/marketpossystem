import 'package:flutter/material.dart';

import '../../../l10n/s.dart';
import '../../shared/models/entities.dart';
import '../../shared/presentation/app_scope.dart';
import '../../shared/presentation/widgets/common_widgets.dart';

class ReceiptSetupPage extends StatefulWidget {
  const ReceiptSetupPage({super.key});

  @override
  State<ReceiptSetupPage> createState() => _ReceiptSetupPageState();
}

class _ReceiptSetupPageState extends State<ReceiptSetupPage> {
  final formKey = GlobalKey<FormState>();
  late TextEditingController marketName;
  late TextEditingController address;
  late TextEditingController phone;
  late TextEditingController footer;
  bool initialized = false;
  bool dirty = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (initialized) return;
    final settings = AppScope.of(context).store.settings;
    marketName = TextEditingController(text: settings.marketName);
    address = TextEditingController(text: settings.address);
    phone = TextEditingController(text: settings.phone);
    footer = TextEditingController(text: settings.receiptFooter);
    initialized = true;
  }

  @override
  void dispose() {
    marketName.dispose();
    address.dispose();
    phone.dispose();
    footer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final s = S.of(context);
    return Row(
      children: [
        Expanded(
          flex: 6,
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: formKey,
                onChanged: () => setState(() => dirty = true),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.tr('settings.receipt_setup_title'),
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(s.tr('settings.receipt_setup_subtitle')),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: marketName,
                      decoration: InputDecoration(
                        labelText: s.tr('settings.market_name'),
                      ),
                      validator: (v) => (v ?? '').trim().isEmpty
                          ? s.tr('common.required')
                          : null,
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: address,
                      decoration: InputDecoration(
                        labelText: s.tr('common.address'),
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: phone,
                      decoration: InputDecoration(
                        labelText: s.tr('common.phone'),
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: footer,
                      maxLines: 3,
                      decoration: InputDecoration(
                        labelText: s.tr('settings.receipt_footer'),
                      ),
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        TextButton(
                          onPressed: () async {
                            if (dirty &&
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
                            footer.text = current.receiptFooter;
                            setState(() => dirty = false);
                          },
                          child: Text(s.tr('common.cancel')),
                        ),
                        const SizedBox(width: 8),
                        FilledButton.icon(
                          onPressed: () {
                            if (!(formKey.currentState?.validate() ?? false)) {
                              return;
                            }
                            app.store.updateSettings(
                              marketName: marketName.text.trim(),
                              address: address.text.trim(),
                              phone: phone.text.trim(),
                              receiptFooter: footer.text.trim(),
                            );
                            app.refresh();
                            setState(() => dirty = false);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(s.tr('settings.receipt_saved')),
                              ),
                            );
                          },
                          icon: const Icon(Icons.save_outlined),
                          label: Text(s.tr('settings.save_receipt_setup')),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 4,
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.tr('settings.receipt_preview'),
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFDFDFC),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFDCE3E0)),
                      ),
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Center(
                            child: Text(
                              marketName.text.trim().isEmpty
                                  ? s.tr('settings.market_name_placeholder')
                                  : marketName.text.trim(),
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          if (address.text.trim().isNotEmpty)
                            Center(child: Text(address.text.trim())),
                          if (phone.text.trim().isNotEmpty)
                            Center(child: Text(phone.text.trim())),
                          const SizedBox(height: 10),
                          Text(s.tr('settings.invoice_preview')),
                          Text(
                            s.tr('pos.date_label', {
                              'value': formatDateTime(DateTime.now()),
                            }),
                          ),
                          const Divider(height: 20),
                          Row(
                            children: [
                              Expanded(
                                child: Text(s.tr('settings.sample_product')),
                              ),
                              Text(s.tr('settings.sample_item_line')),
                              SizedBox(width: 8),
                              Text(
                                s.tr('settings.sample_total_amount'),
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ],
                          ),
                          const Divider(height: 20),
                          Row(
                            children: [
                              Text(
                                s.tr('receipt.total'),
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                s.tr('settings.sample_total_amount'),
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ],
                          ),
                          const Spacer(),
                          Center(
                            child: Text(
                              footer.text.trim().isEmpty
                                  ? s.tr('settings.receipt_footer_placeholder')
                                  : footer.text.trim(),
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Color(0xFF546460)),
                            ),
                          ),
                        ],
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
