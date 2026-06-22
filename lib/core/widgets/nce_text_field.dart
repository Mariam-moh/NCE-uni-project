import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/theme.dart';

/// Reusable styled text field used across the NCE app.
/// Matches the rounded, card-like input style seen in the login screen.
class NceTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final Widget leadingIcon;
  final bool obscureText;
  final Widget? suffixWidget;
  final TextInputType keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final String? Function(String?)? validator;

  const NceTextField({
    super.key,
    required this.controller,
    required this.hintText,
    required this.leadingIcon,
    this.obscureText = false,
    this.suffixWidget,
    this.keyboardType = TextInputType.text,
    this.inputFormatters,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.10),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextFormField(
        controller: controller,
        obscureText: obscureText,
        keyboardType: keyboardType,
        inputFormatters: inputFormatters,
        validator: validator,
        style: AppTextStyles.bodyText.copyWith(
          fontWeight: FontWeight.w600,
          fontSize: 15,
          color: AppColors.darkText,
          letterSpacing: 0.5,
        ),
        textAlign: TextAlign.center,
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: AppTextStyles.caption.copyWith(
            color: AppColors.subtitleText.withValues(alpha: 0.7),
          ),
          // Left icon container with divider
          prefixIcon: _PrefixIconContainer(child: leadingIcon),
          suffixIcon: suffixWidget,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(
              color: AppColors.primaryDark.withValues(alpha: 0.55),
              width: 1.8,
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(
              color: AppColors.primaryDark.withValues(alpha: 0.55),
              width: 1.8,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.primaryDark, width: 2.2),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Colors.redAccent, width: 1.2),
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        ),
      ),
    );
  }
}

class _PrefixIconContainer extends StatelessWidget {
  final Widget child;

  const _PrefixIconContainer({required this.child});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(width: 14),
        child,
        const SizedBox(width: 10),
        Container(width: 1, height: 24, color: AppColors.primary.withValues(alpha: 0.30)),
      ],
    );
  }
}
