import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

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
  String? logoPath;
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
    logoPath = settings.logoPath;
    initialized = true;
  }

  Future<void> _pickLogo() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      allowMultiple: false,
    );
    final selected = result?.files.single.path;
    if (selected == null) return;
    try {
      // Copy the picked image into the app's support folder so the logo keeps
      // working even if the original file is later moved or deleted.
      final dir = await getApplicationSupportDirectory();
      final ext = p.extension(selected);
      final dest = p.join(dir.path, 'store_logo$ext');
      await File(selected).copy(dest);
      if (!mounted) return;
      setState(() {
        logoPath = dest;
        dirty = true;
      });
    } catch (_) {
      if (!mounted) return;
      // Fall back to referencing the original file if the copy fails.
      setState(() {
        logoPath = selected;
        dirty = true;
      });
    }
  }

  void _removeLogo() {
    setState(() {
      logoPath = null;
      dirty = true;
    });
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
                    const SizedBox(height: 16),
                    Text(
                      s.tr('settings.store_logo'),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Container(
                          width: 72,
                          height: 72,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF2F7F5),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: const Color(0xFFD6E6E1)),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: (logoPath != null && logoPath!.isNotEmpty)
                              ? Image.file(
                                  File(logoPath!),
                                  fit: BoxFit.contain,
                                  errorBuilder: (_, _, _) => const Icon(
                                    Icons.broken_image_outlined,
                                    color: Color(0xFF9AA8A4),
                                  ),
                                )
                              : const Icon(
                                  Icons.storefront_outlined,
                                  color: Color(0xFF9AA8A4),
                                ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  OutlinedButton.icon(
                                    onPressed: _pickLogo,
                                    icon: const Icon(Icons.image_outlined),
                                    label: Text(s.tr('settings.choose_logo')),
                                  ),
                                  if (logoPath != null && logoPath!.isNotEmpty)
                                    TextButton.icon(
                                      onPressed: _removeLogo,
                                      icon: const Icon(Icons.delete_outline),
                                      label: Text(s.tr('settings.remove_logo')),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                s.tr('settings.logo_hint'),
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF6B7B77),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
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
                            setState(() {
                              logoPath = current.logoPath;
                              dirty = false;
                            });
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
                              updateLogo: true,
                              logoPath: logoPath,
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
                          if (logoPath != null && logoPath!.isNotEmpty) ...[
                            Center(
                              child: Image.file(
                                File(logoPath!),
                                height: 56,
                                fit: BoxFit.contain,
                                errorBuilder: (_, _, _) =>
                                    const SizedBox.shrink(),
                              ),
                            ),
                            const SizedBox(height: 8),
                          ],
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
