import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// -----------------------------------------------------------------------------
// COMMON TEXT FIELD WIDGET
// -----------------------------------------------------------------------------

class CommonTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData? icon;
  final bool isPassword;
  final bool isNumber;
  final int maxLines;
  final String? Function(String?)? validator;

  // Define theme colors
  static const mochaColor = Color(0xFF4E342E);
  static const accentColor = Color(0xFF8D6E63);

  const CommonTextField({
    super.key,
    required this.controller,
    required this.label,
    this.icon,
    this.isPassword = false,
    this.isNumber = false,
    this.maxLines = 1,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      cursorColor: mochaColor,
      style: const TextStyle(color: mochaColor),
      keyboardType: _getKeyboardType(),
      inputFormatters: isNumber
          ? [FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}'))]
          : null,
      maxLines: maxLines,
      obscureText: isPassword,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: accentColor),
        floatingLabelStyle: const TextStyle(color: mochaColor),
        prefixIcon: icon != null ? Icon(icon, color: mochaColor) : null,
        filled: true,
        fillColor: Colors.white54,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: accentColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: accentColor.withOpacity(0.5)),
        ),
        focusedBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
          borderSide: BorderSide(color: mochaColor, width: 2),
        ),
      ),
      validator: validator ?? _defaultValidator,
    );
  }

  TextInputType _getKeyboardType() {
    if (isPassword) return TextInputType.text;
    if (isNumber) return const TextInputType.numberWithOptions(decimal: true);
    if (label.toLowerCase().contains('email')) {
      return TextInputType.emailAddress;
    }
    return TextInputType.text;
  }

  // A generic fallback validator if none is provided
  String? _defaultValidator(String? value) {
    if (value == null || value.isEmpty) {
      return '$label is required';
    }
    return null;
  }
}
