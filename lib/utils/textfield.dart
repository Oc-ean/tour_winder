import 'package:flutter/material.dart';
import 'package:tour_winder/utils/utils.dart';

class CustomTextField extends StatelessWidget {
  final String labelText;
  final String hintText;
  final double? maxHeight;
  final int? maxLines;
  final TextEditingController? controller;
  final Widget? icon;
  final Color? color;
  final Color? borderColor;
  final bool? readOnly;
  final String? Function(dynamic value)? validator;
  const CustomTextField({
    super.key,
    required this.labelText,
    required this.hintText,
    this.maxHeight,
    this.controller,
    this.icon,
    this.color,
    this.borderColor,
    this.readOnly,
    this.validator,
    this.maxLines,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      // height: maxHeight,
      child: TextFormField(
        controller: controller,
        validator: validator,
        readOnly: readOnly ?? false,
        style: TextStyle(color: color ?? Colors.black),
        decoration: InputDecoration(
          prefixIcon: icon,
          border: OutlineInputBorder(
            borderSide: BorderSide(color: borderColor ?? splash),
          ),
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(color: borderColor ?? splash),
          ),
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(color: borderColor ?? splash),
          ),
          labelText: labelText,
          labelStyle: TextStyle(color: color ?? splash),
          hintText: hintText,
          hintStyle: TextStyle(color: color ?? splash),
        ),
        maxLines: maxLines ?? 5,
        minLines: 1,
      ),
    );
  }
}
