import 'package:flutter/material.dart';

import '../../../../l10n/s.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
    );
  }
}

class EmptyStatePanel extends StatelessWidget {
  const EmptyStatePanel({
    super.key,
    required this.title,
    required this.message,
    required this.onRetry,
  });

  final String title;
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    // Centered when there's room, scrollable when the pane is short — prevents
    // a bottom overflow in tight containers (e.g. the POS cart panel).
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.inbox_rounded,
                      size: 46,
                      color: Color(0xFF8BA09B),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 6),
                    Text(message, textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: onRetry,
                      icon: const Icon(Icons.refresh_rounded),
                      label: Text(s.tr('common.retry')),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class SectionFrame extends StatelessWidget {
  const SectionFrame({
    super.key,
    required this.title,
    required this.subtitle,
    required this.trailing,
    required this.child,
    this.useShadow = false,
  });

  final String title;
  final String subtitle;
  final Widget trailing;
  final Widget child;
  final bool useShadow;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20), // increase border radius
        border: Border.all(
          color: const Color(0xFFE2E8F0),
          width: 1.5,
        ), // Slate 200 border
        boxShadow: useShadow
            ? const [
                BoxShadow(
                  color: Color(0x0A000000), // Soft diffused shadow
                  blurRadius: 30,
                  offset: Offset(0, 10), // stronger drop shadow
                ),
              ]
            : null,
      ),
      child: Column(
        children: [
          // Distinct Header Area
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFF8FAFC),
                  Color(0xFFF1F5F9),
                ], // Slate 50 to 100
              ),
              borderRadius: BorderRadius.vertical(top: Radius.circular(19)),
              border: Border(
                bottom: BorderSide(color: Color(0xFFE2E8F0), width: 1.5),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF0F172A), // Slate 900
                              letterSpacing: -0.5,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          color: Color(0xFF475569), // Slate 600
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                trailing,
              ],
            ),
          ),
          // Body Area
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(20), // More breathing room
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}

class DenseSearchField extends StatelessWidget {
  const DenseSearchField({
    super.key,
    required this.controller,
    required this.hint,
    required this.onChanged,
    this.focusNode,
    this.autofocus = false,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String hint;
  final ValueChanged<String> onChanged;
  final FocusNode? focusNode;
  final bool autofocus;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 290,
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        autofocus: autofocus,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        decoration: InputDecoration(
          hintText: hint,
          prefixIcon: const Icon(Icons.search_rounded),
        ),
      ),
    );
  }
}

Future<bool> showUnsavedChangesDialog(BuildContext context) async {
  final s = S.of(context);
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(s.tr('common.discard_unsaved_title')),
      content: Text(s.tr('common.discard_unsaved_message')),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(s.tr('common.keep_editing')),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(s.tr('common.discard')),
        ),
      ],
    ),
  );
  return result ?? false;
}

Future<bool> showTypedConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
}) async {
  final s = S.of(context);
  final controller = TextEditingController();
  final formKey = GlobalKey<FormState>();
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Form(
        key: formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(message),
            const SizedBox(height: 12),
            TextFormField(
              controller: controller,
              decoration: InputDecoration(
                labelText: s.tr('common.type_confirm'),
              ),
              validator: (value) => (value ?? '').trim() == 'CONFIRM'
                  ? null
                  : s.tr('common.please_type_confirm'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(s.tr('common.cancel')),
        ),
        FilledButton(
          onPressed: () {
            if (formKey.currentState?.validate() ?? false) {
              Navigator.pop(context, true);
            }
          },
          child: Text(s.tr('common.confirm')),
        ),
      ],
    ),
  );
  controller.dispose();
  return result ?? false;
}

Future<bool> showDeleteConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
}) async {
  final s = S.of(context);
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(s.tr('common.cancel')),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFFB3261E),
            foregroundColor: Colors.white,
          ),
          child: Text(s.tr('common.delete')),
        ),
      ],
    ),
  );
  return result ?? false;
}
