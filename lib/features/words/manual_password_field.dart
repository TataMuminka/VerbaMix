import 'package:flutter/material.dart';

/// The passphrase input of the manual builder.
///
/// Suggestion, autocorrection and per-user IME learning are disabled: the text
/// typed here is a password, so a keyboard must not remember it.
class ManualPasswordField extends StatelessWidget {
  const ManualPasswordField({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.onClear,
    required this.label,
    required this.hint,
    required this.clearTooltip,
    required this.isEmpty,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;
  final String label;
  final String hint;
  final String clearTooltip;
  final bool isEmpty;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      minLines: 2,
      maxLines: 5,
      keyboardType: TextInputType.multiline,
      textCapitalization: TextCapitalization.none,
      autocorrect: false,
      enableSuggestions: false,
      enableIMEPersonalizedLearning: false,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        alignLabelWithHint: true,
        suffixIcon: isEmpty
            ? null
            : IconButton(
                tooltip: clearTooltip,
                onPressed: onClear,
                icon: const Icon(Icons.close),
              ),
      ),
    );
  }
}
