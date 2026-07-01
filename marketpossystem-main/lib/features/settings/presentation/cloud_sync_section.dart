import 'package:flutter/material.dart';

import '../../../l10n/s.dart';
import '../../shared/presentation/app_scope.dart';

/// Compact "Cloud sync" control for the Settings page: shows the live pairing
/// status and a Connect/Disconnect action. Pairing inputs live in a dialog so
/// the Settings layout stays compact. Bilingual inline (EN/AR).
class CloudSyncTile extends StatelessWidget {
  const CloudSyncTile({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final sync = app.sync;
    final ar = S.of(context).isArabic;

    final statusText = !sync.isPaired
        ? (ar ? 'غير متصل بالسحابة' : 'Not connected to cloud')
        : sync.isSyncing
        ? (ar ? 'جارٍ المزامنة…' : 'Syncing…')
        : !sync.isOnline
        ? (ar ? 'متصل · غير متصل بالإنترنت' : 'Paired · offline')
        : sync.pendingCount > 0
        ? (ar
              ? '${sync.pendingCount} بانتظار الرفع'
              : '${sync.pendingCount} pending upload')
        : (ar ? 'متصل · تمت المزامنة' : 'Connected · synced');

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF6FAF9),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Icon(
            sync.isPaired ? Icons.cloud_done_rounded : Icons.cloud_off_rounded,
            color: sync.isPaired
                ? const Color(0xFF0D7B72)
                : const Color(0xFF94A3B8),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ar ? 'مزامنة السحابة' : 'Cloud sync',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(
                  statusText,
                  style: const TextStyle(color: Color(0xFF64748B)),
                ),
              ],
            ),
          ),
          if (sync.isPaired)
            TextButton(
              onPressed: () async {
                await sync.unpair();
                app.refresh();
              },
              child: Text(ar ? 'قطع الاتصال' : 'Disconnect'),
            )
          else
            OutlinedButton.icon(
              onPressed: () => _showPairDialog(context),
              icon: const Icon(Icons.link_rounded, size: 18),
              label: Text(ar ? 'اتصال' : 'Connect'),
            ),
        ],
      ),
    );
  }

  Future<void> _showPairDialog(BuildContext context) {
    return showDialog<void>(
      context: context,
      builder: (_) => const _PairDialog(),
    );
  }
}

class _PairDialog extends StatefulWidget {
  const _PairDialog();

  @override
  State<_PairDialog> createState() => _PairDialogState();
}

class _PairDialogState extends State<_PairDialog> {
  final _url = TextEditingController(text: 'http://localhost:8080');
  final _code = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _url.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _connect() async {
    final app = AppScope.of(context);
    final url = _url.text.trim();
    final code = _code.text.trim();
    if (url.isEmpty || code.isEmpty) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final ok = await app.sync.pair(baseUrl: url, pairingCode: code);
    if (!mounted) return;
    if (ok) {
      app.refresh();
      Navigator.of(context).pop();
    } else {
      setState(() {
        _busy = false;
        _error = app.sync.lastError;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final ar = S.of(context).isArabic;
    return AlertDialog(
      title: Text(ar ? 'الاتصال بالسحابة' : 'Connect to cloud'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _url,
            decoration: InputDecoration(
              labelText: ar ? 'عنوان الخادم' : 'Server URL',
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _code,
            decoration: InputDecoration(
              labelText: ar ? 'رمز الاقتران' : 'Pairing code',
            ),
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _busy ? null : _connect(),
          ),
          if (_error != null) ...[
            const SizedBox(height: 10),
            Text(_error!, style: const TextStyle(color: Color(0xFF9B1C1C))),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.of(context).pop(),
          child: Text(ar ? 'إلغاء' : 'Cancel'),
        ),
        FilledButton(
          onPressed: _busy ? null : _connect,
          child: _busy
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(ar ? 'اتصال' : 'Connect'),
        ),
      ],
    );
  }
}
