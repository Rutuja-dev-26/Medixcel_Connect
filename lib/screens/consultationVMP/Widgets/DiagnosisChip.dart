import 'package:flutter/material.dart';

class DiagnosisChip extends StatelessWidget {
  final String label;
  final VoidCallback? onRemove;

  const DiagnosisChip({
    super.key,
    required this.label,
    this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Chip(
      backgroundColor: Colors.blue.shade50,
      label: Text(
        label,
        style: const TextStyle(fontSize: 14),
      ),
      deleteIcon: const Icon(Icons.close, size: 18),
      onDeleted: onRemove,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
    );
  }
}
