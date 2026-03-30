import 'package:carpool_rider_training/themes/app_theme.dart';
import 'package:flutter/material.dart';

class CustomFormField extends StatelessWidget {
  final TextEditingController controller;
  final String field;
  final IconData icon;
  const CustomFormField({
    super.key,
    required this.controller,
    required this.icon,
    required this.field,
  });

  @override
  Widget build(BuildContext context) {
    final tS = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTheme.s16),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          label: Text(field, style: tS.titleMedium),
          floatingLabelBehavior: FloatingLabelBehavior.always,
          hint: Text('Enter your $field', style: tS.bodySmall),
          prefixIcon: Icon(icon, color: Colors.black),
        ),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Please enter your $field';
          }
          return null;
        },
      ),
    );
  }
}
