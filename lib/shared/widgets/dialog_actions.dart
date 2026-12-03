import 'package:flutter/material.dart';

/// Keeps a secondary and a primary dialog action on one line.
class DialogActionsRow extends StatelessWidget {
  const DialogActionsRow({
    super.key,
    required this.secondary,
    required this.primary,
  });

  final Widget secondary;
  final Widget primary;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.max,
      mainAxisAlignment: MainAxisAlignment.end,
      children: [secondary, const SizedBox(width: 8), primary],
    );
  }
}
