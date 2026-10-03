import 'package:flutter/material.dart';
import '../constants/theme.dart';

class CalculatorOptionButton extends StatelessWidget {
  final String? selectedValue;
  final String placeholder;
  final List<CalculatorOption> options;
  final Function(String) onSelected;

  const CalculatorOptionButton({
    super.key,
    required this.selectedValue,
    required this.placeholder,
    required this.options,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      initialValue: selectedValue,
      items: options
          .map(
            (o) =>
                DropdownMenuItem<String>(value: o.value, child: Text(o.label)),
          )
          .toList(),
      onChanged: (v) {
        if (v != null) onSelected(v);
      },
      decoration: InputDecoration(labelText: placeholder),
    );
  }
}

class CalculatorOption {
  final String label;
  final String value;

  const CalculatorOption({required this.label, required this.value});
}

class CalculatorToggleButton extends StatelessWidget {
  final bool isSelected;
  final String label;
  final VoidCallback onTap;

  const CalculatorToggleButton({
    super.key,
    required this.isSelected,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: AppTheme.spaceXs),
      child: (isSelected
          ? FilledButton(onPressed: onTap, child: Text(label))
          : FilledButton.tonal(onPressed: onTap, child: Text(label))),
    );
  }
}

class CalculatorInputField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final TextInputType? keyboardType;
  final String? suffixText;
  final String? hintText;

  const CalculatorInputField({
    super.key,
    required this.controller,
    required this.label,
    this.keyboardType,
    this.suffixText,
    this.hintText,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      textInputAction: TextInputAction.next,
      decoration: InputDecoration(
        labelText: label,
        hintText: hintText,
        suffixText: suffixText,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppTheme.spaceLg,
          vertical: AppTheme.spaceMd,
        ),
      ),
    );
  }
}
