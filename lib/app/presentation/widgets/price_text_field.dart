import 'package:flutter/material.dart';

class PriceTextField extends StatelessWidget {
  final TextEditingController controller;
  const PriceTextField({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.number,
      decoration: const InputDecoration(labelText: 'Price (integer)'),
      validator: (v) {
        if (v == null || v.trim().isEmpty) return 'Price is required';
        final n = int.tryParse(v.trim());
        if (n == null || n < 0) return 'Invalid price';
        return null;
      },
    );
  }
}
