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
      decoration: InputDecoration(
        labelText: placeholder,
        filled: true,
        fillColor: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.28),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppTheme.spaceLg,
          vertical: AppTheme.spaceMd,
        ),
      ),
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
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppTheme.spaceXs),
      child: isSelected
          ? FilledButton.icon(
              onPressed: onTap,
              icon: const Icon(Icons.check_rounded, size: 18),
              label: Text(label),
            )
          : OutlinedButton(
              onPressed: onTap,
              style: OutlinedButton.styleFrom(
                foregroundColor: cs.onSurface,
                backgroundColor: cs.surfaceContainerHighest.withValues(alpha: 0.55),
                minimumSize: const Size(0, AppTheme.controlHeight),
                padding: const EdgeInsets.symmetric(horizontal: AppTheme.spaceLg, vertical: AppTheme.spaceSm),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                  side: BorderSide(color: cs.outlineVariant),
                ),
              ),
              child: Text(label),
            ),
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
        filled: true,
        fillColor: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.28),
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
          flex: 3,
          child: HibirGlassActionButton(
            label: 'Calculate clinical result',
            tooltip: isBusy ? 'Calculating' : 'Calculate',
            accentColor: cs.primary,
            isActive: !isBusy && onCalculate != null,
            icon: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isBusy)
                  SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: cs.primary,
                    ),
                  )
                else
                  const Icon(Icons.calculate_rounded),
                const SizedBox(width: AppTheme.spaceSm),
                const Flexible(
                  child: Text(
                    'Calculate',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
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
          flex: 2,
          child: HibirGlassActionButton(
            label: 'Reset calculator inputs',
            tooltip: 'Reset',
            icon: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.refresh_rounded),
                SizedBox(width: AppTheme.spaceSm),
                Flexible(
                  child: Text(
                    'Reset',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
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
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final textTheme = theme.textTheme;
    final isDark = theme.brightness == Brightness.dark;
    final isCritical =
        output.isEmergency ||
        (output.redFlags?.isNotEmpty ?? false) ||
        output.emergencyEscalation != null;
    final accent = isCritical ? cs.error : cs.primary;

    return HibirGlassSurface(
      radius: AppTheme.radiusXl,
      padding: const EdgeInsets.all(AppTheme.spaceLg),
      accentColor: accent,
      borderWidth: isCritical ? 1.8 : 1.0,
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(
                    isCritical
                        ? Icons.emergency_rounded
                        : Icons.analytics_outlined,
                    color: accent,
                    size: 20,
                  ),
                ),
                const SizedBox(width: AppTheme.spaceMd),
                Expanded(
                  child: Text(
                    'Calculated Result',
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: accent,
                    ),
                  ),
                ),
                if (isCritical)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: cs.error,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'CRITICAL',
                      style: textTheme.labelSmall?.copyWith(
                        color: cs.onError,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppTheme.spaceMd),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isCritical
                    ? cs.errorContainer.withValues(alpha: 0.5)
                    : accent.withValues(alpha: isDark ? 0.12 : 0.06),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    output.value,
                    style: AppTheme.monoStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: accent,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    output.interpretation,
                    style: textTheme.bodyMedium?.copyWith(
                      color: cs.onSurface,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
            if (isCritical) ...[
              const SizedBox(height: AppTheme.spaceMd),
              _EscalationPanel(output: output),
            ],
          ],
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
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cs.errorContainer,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        border: Border.all(color: cs.error, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: cs.onErrorContainer, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'EMERGENCY ESCALATION & RED FLAGS',
                  style: textTheme.labelMedium?.copyWith(
                    color: cs.onErrorContainer,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.4,
                  ),
                ),
              ),
            ],
          ),
          if (output.emergencyEscalation != null) ...[
            const SizedBox(height: 6),
            Text(
              output.emergencyEscalation!,
              style: textTheme.bodySmall?.copyWith(
                color: cs.onErrorContainer,
                fontWeight: FontWeight.w600,
                height: 1.4,
              ),
            ),
          ],
          ...?output.redFlags?.map(
            (flag) => Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                '• $flag',
                style: textTheme.bodySmall?.copyWith(
                  color: cs.onErrorContainer,
                  height: 1.35,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
