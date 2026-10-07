import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:hibir/constants/theme.dart';
import 'package:hibir/models/calculator_model.dart';
import 'package:hibir/data/content_catalog.dart';
import 'package:hibir/widgets/safety/clinical_safety_shell.dart';
import 'package:hibir/widgets/calculator_widgets.dart';

class CalculatorScreen extends StatefulWidget {
  final ClinicalCalculator calculator;

  const CalculatorScreen({super.key, required this.calculator});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  final _formKey = GlobalKey<FormState>();
  late Map<String, dynamic> _inputValues;
  final Map<String, String?> _physiologicWarnings = {};
  CalculatorOutput? _output;

  @override
  void initState() {
    super.initState();
    _inputValues = {
      for (var input in widget.calculator.inputs) input.id: input.defaultValue,
    };
  }

  void _calculate() {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      setState(() {
        _output = widget.calculator.calculate(_inputValues);
      });
    }
  }

  void _reset() {
    _formKey.currentState!.reset();
    setState(() {
      _inputValues = {
        for (var input in widget.calculator.inputs)
          input.id: input.defaultValue,
      };
      _physiologicWarnings.clear();
      _output = null;
    });
  }

  void _checkPhysiologicRange(CalculatorInput input, String? value) {
    if (value == null || value.trim().isEmpty) {
      if (_physiologicWarnings.containsKey(input.id)) {
        setState(() => _physiologicWarnings.remove(input.id));
      }
      return;
    }

    final number = num.tryParse(value);
    if (number != null && input.warningRules != null) {
      final warnMin = input.warningRules!['warnMin'] as num?;
      final warnMax = input.warningRules!['warnMax'] as num?;
      final msg =
          input.warningRules!['message'] as String? ??
          'Physiologically unusual value. Please confirm.';

      if ((warnMin != null && number < warnMin) ||
          (warnMax != null && number > warnMax)) {
        if (_physiologicWarnings[input.id] != msg) {
          setState(() => _physiologicWarnings[input.id] = msg);
        }
        return;
      }
    }

    if (_physiologicWarnings.containsKey(input.id)) {
      setState(() => _physiologicWarnings.remove(input.id));
    }
  }

  Color _getModuleColor(String module) {
    switch (module.toLowerCase()) {
      case 'obgyn':
        return AppTheme.obgynColor;
      case 'pediatrics':
        return AppTheme.pediatricsColor;
      case 'surgery':
        return AppTheme.surgeryColor;
      case 'internal_medicine':
      case 'medicine':
      default:
        return AppTheme.medicineColor;
    }
  }

  String _getModuleBadge(String module) {
    switch (module.toLowerCase()) {
      case 'obgyn':
        return '🤰 ObGyn';
      case 'pediatrics':
        return '👶 Pediatrics';
      case 'surgery':
        return '🔪 Surgery';
      case 'internal_medicine':
      case 'medicine':
      default:
        return '🩺 Internal Medicine';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final color = _getModuleColor(widget.calculator.module);

    return GlassScaffold(
      backgroundColor: cs.surface,
      body: Material(
        type: MaterialType.transparency,
        child: DefaultTextStyle(
          style: TextStyle(
            color: cs.onSurface,
            decoration: TextDecoration.none,
            fontFamily: theme.textTheme.bodyMedium?.fontFamily,
          ),
          child: CustomScrollView(
            slivers: [
              // ── Collapsible SliverAppBar Header ───────────────────────
              SliverAppBar(
                expandedHeight: 140,
                pinned: true,
                backgroundColor: cs.surface,
                foregroundColor: cs.onSurface,
                actions: [
                  IconButton(
                    icon: const Icon(Icons.refresh_rounded),
                    tooltip: 'Reset',
                    onPressed: _reset,
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  titlePadding: const EdgeInsets.fromLTRB(
                      60, 0, AppTheme.spaceLg, AppTheme.spaceMd),
                  title: Text(
                    widget.calculator.name,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  background: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          color.withAlpha(30),
                          cs.surface,
                        ],
                      ),
                    ),
                    child: SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(
                            60, AppTheme.spaceSm, AppTheme.spaceLg, 0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: AppTheme.spaceMd,
                                  vertical: AppTheme.spaceXs),
                              decoration: BoxDecoration(
                                color: color.withAlpha(30),
                                borderRadius:
                                    BorderRadius.circular(AppTheme.radiusMd),
                              ),
                              child: Text(
                                _getModuleBadge(widget.calculator.module),
                                style: theme.textTheme.labelMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: color,
                                ),
                              ),
                            ),
                            const SizedBox(height: AppTheme.spaceXs),
                            Text(
                              widget.calculator.description,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // ── Content ───────────────────────────────────────────────
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(AppTheme.spaceLg,
                    AppTheme.spaceSm, AppTheme.spaceLg, AppTheme.spaceXxl),
                sliver: SliverToBoxAdapter(
                  child: ClinicalSafetyShell(
                    metadata: ContentCatalog.forCalculator(widget.calculator),
                    warnings: widget.calculator.safetyWarnings,
                    isHighRisk: widget.calculator.isHighRisk,
                    showProvenance: true,
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          ...widget.calculator.inputs.map((input) {
                            return Padding(
                              padding: const EdgeInsets.only(
                                  bottom: AppTheme.spaceLg),
                              child: _buildInputWidget(input),
                            );
                          }),
                          const SizedBox(height: AppTheme.spaceMd),
                          CalculatorActionRow(
                              onCalculate: _calculate, onReset: _reset),
                          if (_output != null) ...[
                            const SizedBox(height: AppTheme.spaceXl),
                            _buildOutputWidget(_output!),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputWidget(CalculatorInput input) {
    final hasWarning = _physiologicWarnings.containsKey(input.id);
    final warningText = _physiologicWarnings[input.id];

    switch (input.type) {
      case InputType.number:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextFormField(
              initialValue: _inputValues[input.id]?.toString(),
              decoration: InputDecoration(
                labelText: input.label,
                suffixText: input.unit,
                helperText: input.helperText,
                border: const OutlineInputBorder(),
              ),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              onChanged: (val) => _checkPhysiologicRange(input, val),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter a value for ${input.label}';
                }
                final number = num.tryParse(value);
                if (number == null) {
                  return 'Please enter a valid number';
                }
                if (input.validationRules != null) {
                  if (input.validationRules!.containsKey('min') &&
                      number < input.validationRules!['min']) {
                    return 'Value must be at least ${input.validationRules!['min']} ${input.unit ?? ""}';
                  }
                  if (input.validationRules!.containsKey('max') &&
                      number > input.validationRules!['max']) {
                    return 'Value must be at most ${input.validationRules!['max']} ${input.unit ?? ""}';
                  }
                }
                return null;
              },
              onSaved: (value) {
                _inputValues[input.id] = num.tryParse(value ?? '');
              },
            ),
            if (hasWarning)
              Padding(
                padding: const EdgeInsets.only(top: AppTheme.spaceXs, left: AppTheme.spaceXs),
                child: Row(
                  children: [
                    Icon(
                      Icons.warning_amber_rounded,
                      color: AppTheme.warningColor,
                      size: 16,
                    ),
                    const SizedBox(width: AppTheme.spaceXs),
                    Expanded(
                      child: Text(
                        warningText!,
                        style: TextStyle(
                          color: AppTheme.warningColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      case InputType.text:
        return TextFormField(
          initialValue: _inputValues[input.id]?.toString(),
          decoration: InputDecoration(
            labelText: input.label,
            suffixText: input.unit,
            helperText: input.helperText,
            border: const OutlineInputBorder(),
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter a value';
            }
            return null;
          },
          onSaved: (value) {
            _inputValues[input.id] = value;
          },
        );
      case InputType.dropdown:
        return DropdownButtonFormField<String>(
          initialValue: _inputValues[input.id],
          decoration: InputDecoration(
            labelText: input.label,
            helperText: input.helperText,
            border: const OutlineInputBorder(),
          ),
          items: input.options!
              .map(
                (option) =>
                    DropdownMenuItem(value: option, child: Text(option)),
              )
              .toList(),
          onChanged: (value) {
            setState(() {
              _inputValues[input.id] = value;
            });
          },
          onSaved: (value) {
            _inputValues[input.id] = value;
          },
        );
      case InputType.toggle:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(input.label, style: Theme.of(context).textTheme.titleSmall),
            if (input.helperText != null)
              Padding(
                padding: const EdgeInsets.only(top: AppTheme.spaceXs, bottom: AppTheme.spaceSm),
                child: Text(
                  input.helperText!,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              )
            else
              const SizedBox(height: AppTheme.spaceSm),
            SegmentedButton<String>(
              segments: input.options!
                  .map(
                    (option) =>
                        ButtonSegment(value: option, label: Text(option)),
                  )
                  .toList(),
              selected: {_inputValues[input.id]},
              onSelectionChanged: (newSelection) {
                setState(() {
                  _inputValues[input.id] = newSelection.first;
                });
              },
            ),
          ],
        );
    }
  }

  Widget _buildOutputWidget(CalculatorOutput output) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isCritical =
        output.isEmergency ||
        (output.redFlags != null && output.redFlags!.isNotEmpty) ||
        output.emergencyEscalation != null;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: isCritical
            ? cs.errorContainer.withValues(alpha: 0.15)
            : cs.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        border: Border.all(
          color: isCritical ? cs.error : cs.outlineVariant.withValues(alpha: 0.4),
          width: isCritical ? 2 : 1,
        ),
      ),
      padding: const EdgeInsets.all(AppTheme.spaceLg),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  isCritical ? Icons.emergency : Icons.assessment_outlined,
                  color: isCritical ? cs.error : cs.primary,
                ),
                const SizedBox(width: AppTheme.spaceSm),
                Expanded(
                  child: Text(
                    'Calculated Result',
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: isCritical ? cs.error : cs.onSurface,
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
                      color: isCritical ? cs.error : cs.primary,
                    ),
                  ),
                  const SizedBox(height: AppTheme.spaceXs),
                  Text(
                    output.interpretation,
                    style: textTheme.bodyMedium?.copyWith(
                      height: 1.35,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),

            if (output.emergencyEscalation != null ||
                (output.redFlags != null && output.redFlags!.isNotEmpty)) ...[
              const SizedBox(height: AppTheme.spaceLg),
              Container(
                padding: const EdgeInsets.all(AppTheme.spaceMd),
                decoration: BoxDecoration(
                  color: cs.errorContainer,
                  borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                  border: Border.all(color: cs.error),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.warning_amber_rounded,
                          color: cs.onErrorContainer,
                        ),
                        const SizedBox(width: AppTheme.spaceSm),
                        Expanded(
                          child: Text(
                            'EMERGENCY ESCALATION & RED FLAGS',
                            style: textTheme.titleSmall?.copyWith(
                              color: cs.onErrorContainer,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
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
                    if (output.redFlags != null) ...[
                      const SizedBox(height: AppTheme.spaceXs),
                      ...output.redFlags!.map(
                        (flag) => Padding(
                          padding: const EdgeInsets.only(top: AppTheme.spaceXs),
                          child: Text(
                            '• $flag',
                            style: textTheme.bodySmall?.copyWith(
                              color: cs.onErrorContainer,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],

            if (output.whatItMeans != null) ...[
              const SizedBox(height: AppTheme.spaceLg),
              Text(
                'What This Means',
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: AppTheme.spaceXs),
              Text(
                output.whatItMeans!,
                style: textTheme.bodySmall?.copyWith(height: 1.35),
              ),
            ],

            if (output.doNotUseWhen != null &&
                output.doNotUseWhen!.isNotEmpty) ...[
              const SizedBox(height: AppTheme.spaceLg),
              Row(
                children: [
                  const Icon(Icons.block, color: AppTheme.errorColor, size: 16),
                  const SizedBox(width: AppTheme.spaceXs),
                  Expanded(
                    child: Text(
                      'Contraindications / Do Not Use When:',
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.errorColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppTheme.spaceXs),
              ...output.doNotUseWhen!.map(
                (c) => Padding(
                  padding: const EdgeInsets.only(top: AppTheme.spaceXs),
                  child: Text('• $c', style: textTheme.bodySmall),
                ),
              ),
            ],

            if (output.monitor != null && output.monitor!.isNotEmpty) ...[
              const SizedBox(height: AppTheme.spaceLg),
              Row(
                children: [
                  Icon(
                    Icons.monitor_heart_outlined,
                    color: cs.primary,
                    size: 16,
                  ),
                  const SizedBox(width: AppTheme.spaceXs),
                  Expanded(
                    child: Text(
                      'Monitoring & Reassessment:',
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppTheme.spaceXs),
              ...output.monitor!.map(
                (m) => Padding(
                  padding: const EdgeInsets.only(top: AppTheme.spaceXs),
                  child: Text('• $m', style: textTheme.bodySmall),
                ),
              ),
            ],

            const SizedBox(height: AppTheme.spaceLg),
            Container(
              padding: const EdgeInsets.all(AppTheme.spaceSm + AppTheme.spaceXs),
              decoration: BoxDecoration(
                color: cs.surfaceContainerHighest.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(AppTheme.radiusSm),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.health_and_safety_outlined,
                    size: 16,
                    color: cs.onSurfaceVariant,
                  ),
                  const SizedBox(width: AppTheme.spaceSm),
                  Expanded(
                    child: Text(
                      widget.calculator.falseReassuranceWarning ??
                          'Caution against false reassurance: A low or normal score '
                              'does not guarantee stability. Always evaluate clinical '
                              'trajectory, bedside vitals, and senior clinician review.',
                      style: textTheme.labelSmall?.copyWith(
                        color: cs.onSurfaceVariant,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
  }
}
