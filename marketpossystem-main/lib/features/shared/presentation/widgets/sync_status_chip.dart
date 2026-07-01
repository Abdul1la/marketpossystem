import 'package:flutter/material.dart';

import '../../../../l10n/s.dart';
import '../app_scope.dart';

/// Top-bar chip reflecting the live [SyncService] state. Bilingual inline
/// (EN/AR) — these few strings are kept out of the .arb pipeline on purpose.
class SyncStatusChip extends StatelessWidget {
  const SyncStatusChip({super.key});

  @override
  Widget build(BuildContext context) {
    final sync = AppScope.of(context).sync;
    final ar = S.of(context).isArabic;

    final IconData icon;
    final String text;
    final Color bg;
    final Color fg;

    if (!sync.isPaired) {
      icon = Icons.offline_bolt_rounded;
      text = ar ? 'وضع عمل محلي' : 'Local mode';
      bg = const Color(0xFFD9F1EA);
      fg = const Color(0xFF145C50);
    } else if (sync.isSyncing) {
      icon = Icons.sync_rounded;
      text = ar ? 'جارٍ المزامنة…' : 'Syncing…';
      bg = const Color(0xFFDDEBFF);
      fg = const Color(0xFF1D4ED8);
    } else if (!sync.isOnline) {
      final n = sync.pendingCount;
      icon = Icons.cloud_off_rounded;
      text = n > 0
          ? (ar ? 'غير متصل · $n بانتظار الرفع' : 'Offline · $n pending')
          : (ar ? 'غير متصل' : 'Offline');
      bg = const Color(0xFFFDE8E8);
      fg = const Color(0xFF9B1C1C);
    } else if (sync.pendingCount > 0) {
      icon = Icons.cloud_upload_rounded;
      text = ar
          ? '${sync.pendingCount} بانتظار الرفع'
          : '${sync.pendingCount} pending';
      bg = const Color(0xFFFFF3D6);
      fg = const Color(0xFF92580A);
    } else {
      icon = Icons.cloud_done_rounded;
      text = ar ? 'تمت المزامنة' : 'Synced';
      bg = const Color(0xFFD9F1EA);
      fg = const Color(0xFF145C50);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: fg),
          const SizedBox(width: 6),
          Text(text, style: TextStyle(color: fg, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
