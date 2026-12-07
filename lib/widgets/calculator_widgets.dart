import 'package:flutter/material.dart';
import '../constants/theme.dart';
import '../models/calculator_model.dart';
import 'hibir_glass_components.dart';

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
      key: ValueKey('$placeholder-$selectedValue'),
      isExpanded: true,
      initialValue: selectedValue,
      items: options
          .map(
            (o) => DropdownMenuItem<String>(
              value: o.value,
              child: Text(
                o.label,
                overflow: TextOverflow.ellipsis,
              ),
            ),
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

class CalculatorActionRow extends StatelessWidget {
  final VoidCallback? onCalculate;
  final VoidCallback? onReset;
  final bool isBusy;

  const CalculatorActionRow({
    super.key,
    required this.onCalculate,
    required this.onReset,
    this.isBusy = false,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      children: [
        Expanded(
          child: HibirGlassActionButton(
            label: 'Calculate clinical result',
            tooltip: isBusy ? 'Calculating' : 'Calculate',
            icon: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isBusy)
                  SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: cs.onSurface,
                    ),
                  )
                else
                  const Icon(Icons.calculate_rounded),
                const SizedBox(width: AppTheme.spaceSm),
                const Flexible(
                  child: Text('Calculate', maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
              ],
            ),
            onPressed: isBusy ? null : onCalculate,
            enabled: !isBusy && onCalculate != null,
            width: 160,
            height: 52,
          ),
        ),
        const SizedBox(width: AppTheme.spaceMd),
        Expanded(
          child: HibirGlassActionButton(
            label: 'Reset calculator inputs',
            tooltip: 'Reset',
            icon: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.refresh_rounded),
                SizedBox(width: AppTheme.spaceSm),
                Flexible(
                  child: Text('Reset', maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
              ],
            ),
            onPressed: isBusy ? null : onReset,
            enabled: !isBusy && onReset != null,
            width: 140,
            height: 52,
          ),
        ),
      ],
    );
  }
}

class CalculatorResultCard extends StatelessWidget {
  final CalculatorOutput output;

  const CalculatorResultCard({super.key, required this.output});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isCritical =
        output.isEmergency ||
        (output.redFlags?.isNotEmpty ?? false) ||
        output.emergencyEscalation != null;
    final accent = isCritical ? cs.error : cs.primary;

    return Card(
      elevation: 0,
      color: isCritical ? cs.errorContainer.withAlpha(35) : cs.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        side: BorderSide(color: accent, width: isCritical ? 2 : 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spaceLg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  isCritical ? Icons.emergency : Icons.assessment_outlined,
                  color: accent,
                ),
                const SizedBox(width: AppTheme.spaceSm),
                Expanded(
                  child: Text(
                    'Calculated Result',
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: accent,
                    ),
                  ),
                ),
                if (isCritical)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppTheme.spaceSm,
                      vertical: AppTheme.spaceXs,
                    ),
                    decoration: BoxDecoration(
                      color: cs.error,
                      borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                    ),
                    child: Text(
                      'CRITICAL',
                      style: textTheme.labelSmall?.copyWith(
                        color: cs.onError,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppTheme.spaceMd),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppTheme.spaceMd),
              decoration: BoxDecoration(
                color: isCritical
                    ? cs.errorContainer.withValues(alpha: 0.5)
                    : cs.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(AppTheme.radiusSm),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    output.value,
                    style: textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: accent,
                    ),
                  ),
                  const SizedBox(height: AppTheme.spaceXs),
                  Text(output.interpretation, style: textTheme.bodyMedium),
                ],
              ),
            ),
            if (isCritical) ...[
              const SizedBox(height: AppTheme.spaceMd),
              _EscalationPanel(output: output),
            ],
          ],
        ),
      ),
    );
  }
}

class _EscalationPanel extends StatelessWidget {
  final CalculatorOutput output;

  const _EscalationPanel({required this.output});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(AppTheme.spaceMd),
      decoration: BoxDecoration(
        color: cs.errorContainer,
        borderRadius: BorderRadius.circular(AppTheme.radiusSm),
        border: Border.all(color: cs.error),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'EMERGENCY ESCALATION & RED FLAGS',
            style: textTheme.titleSmall?.copyWith(
              color: cs.onErrorContainer,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (output.emergencyEscalation != null) ...[
            const SizedBox(height: AppTheme.spaceXs),
            Text(
              output.emergencyEscalation!,
              style: textTheme.bodySmall?.copyWith(
                color: cs.onErrorContainer,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          ...?output.redFlags?.map(
            (flag) => Text(
              '• $flag',
              style: textTheme.bodySmall?.copyWith(color: cs.onErrorContainer),
            ),
          ),
        ],
      ),
    );
  }
}
