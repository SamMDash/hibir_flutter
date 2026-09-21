import 'package:flutter/material.dart';
import 'package:hibir/models/calculator_model.dart';
import 'package:hibir/data/content_catalog.dart';
import 'package:hibir/widgets/safety/clinical_safety_shell.dart';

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
      for (var input in widget.calculator.inputs)
        input.id: input.defaultValue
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
          input.id: input.defaultValue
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
      final msg = input.warningRules!['message'] as String? ??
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.calculator.name),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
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
                    padding: const EdgeInsets.only(bottom: 16.0),
                    child: _buildInputWidget(input),
                  );
                }),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _calculate,
                        icon: const Icon(Icons.calculate),
                        label: const Text('Calculate'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _reset,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Reset'),
                      ),
                    ),
                  ],
                ),
                if (_output != null) ...[
                  const SizedBox(height: 24),
                  _buildOutputWidget(_output!),
                ],
              ],
            ),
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
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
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
                padding: const EdgeInsets.only(top: 6, left: 4),
                child: Row(
                  children: [
                    const Icon(Icons.warning_amber_rounded,
                        color: Colors.orange, size: 16),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        warningText!,
                        style: TextStyle(
                          color: Colors.orange.shade800,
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
              .map((option) => DropdownMenuItem(
                    value: option,
                    child: Text(option),
                  ))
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
                padding: const EdgeInsets.only(top: 2, bottom: 6),
                child: Text(
                  input.helperText!,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              )
            else
              const SizedBox(height: 6),
            SegmentedButton<String>(
              segments: input.options!
                  .map((option) => ButtonSegment(
                        value: option,
                        label: Text(option),
                      ))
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
    final isCritical = output.isEmergency ||
        (output.redFlags != null && output.redFlags!.isNotEmpty) ||
        output.emergencyEscalation != null;

    return Card(
      elevation: 2,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isCritical ? cs.error : cs.outlineVariant,
          width: isCritical ? 2 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  isCritical ? Icons.emergency : Icons.assessment_outlined,
                  color: isCritical ? cs.error : cs.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Calculated Result',
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: isCritical ? cs.error : cs.onSurface,
                  ),
                ),
                const Spacer(),
                if (isCritical)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: cs.error,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'CRITICAL',
                      style: TextStyle(
                        color: cs.onError,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),

            // Value & Primary Score
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isCritical
                    ? cs.errorContainer.withValues(alpha: 0.5)
                    : cs.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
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
                  const SizedBox(height: 6),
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

            // Emergency Escalation Banner
            if (output.emergencyEscalation != null ||
                (output.redFlags != null && output.redFlags!.isNotEmpty)) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: cs.errorContainer,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: cs.error),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.warning_amber_rounded,
                            color: cs.onErrorContainer),
                        const SizedBox(width: 8),
                        Text(
                          'EMERGENCY ESCALATION & RED FLAGS',
                          style: textTheme.titleSmall?.copyWith(
                            color: cs.onErrorContainer,
                            fontWeight: FontWeight.bold,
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
                        ),
                      ),
                    ],
                    if (output.redFlags != null) ...[
                      const SizedBox(height: 6),
                      ...output.redFlags!.map((flag) => Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(
                              '• $flag',
                              style: textTheme.bodySmall?.copyWith(
                                color: cs.onErrorContainer,
                              ),
                            ),
                          )),
                    ],
                  ],
                ),
              ),
            ],

            // What it means
            if (output.whatItMeans != null) ...[
              const SizedBox(height: 16),
              Text(
                'What This Means',
                style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                output.whatItMeans!,
                style: textTheme.bodySmall?.copyWith(height: 1.35),
              ),
            ],

            // Do not use when (Contraindications)
            if (output.doNotUseWhen != null &&
                output.doNotUseWhen!.isNotEmpty) ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  const Icon(Icons.block, color: Colors.red, size: 16),
                  const SizedBox(width: 6),
                  Text(
                    'Contraindications / Do Not Use When:',
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.red.shade800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              ...output.doNotUseWhen!.map((c) => Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text('• $c', style: textTheme.bodySmall),
                  )),
            ],

            // Monitoring Requirements
            if (output.monitor != null && output.monitor!.isNotEmpty) ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  Icon(Icons.monitor_heart_outlined,
                      color: cs.primary, size: 16),
                  const SizedBox(width: 6),
                  Text(
                    'Monitoring & Reassessment:',
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              ...output.monitor!.map((m) => Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text('• $m', style: textTheme.bodySmall),
                  )),
            ],

            // False Reassurance Disclaimer
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: cs.surfaceContainerHighest.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.health_and_safety_outlined,
                      size: 16, color: cs.onSurfaceVariant),
                  const SizedBox(width: 8),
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
      ),
    );
  }
}