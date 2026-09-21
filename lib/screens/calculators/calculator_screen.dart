import 'package:flutter/material.dart';
import 'package:hibir/models/calculator_model.dart';
import 'package:hibir/data/content_catalog.dart';
import 'package:hibir/widgets/content_provenance_panel.dart';

class CalculatorScreen extends StatefulWidget {
  final ClinicalCalculator calculator;

  const CalculatorScreen({super.key, required this.calculator});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  final _formKey = GlobalKey<FormState>();
  late Map<String, dynamic> _inputValues;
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
      _output = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.calculator.name),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ...widget.calculator.inputs.map((input) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16.0),
                  child: _buildInputWidget(input),
                );
              }),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _calculate,
                      child: const Text('Calculate'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _reset,
                      child: const Text('Reset'),
                    ),
                  ),
                ],
              ),
              if (_output != null) ...[
                const SizedBox(height: 24),
                _buildOutputWidget(_output!),
              ],
              const SizedBox(height: 32),
              ContentProvenancePanel(
                metadata: ContentCatalog.forCalculator(widget.calculator),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputWidget(CalculatorInput input) {
    switch (input.type) {
      case InputType.number:
        return TextFormField(
          initialValue: _inputValues[input.id]?.toString(),
          decoration: InputDecoration(
            labelText: input.label,
            suffixText: input.unit,
          ),
          keyboardType: TextInputType.number,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter a value';
            }
            final number = num.tryParse(value);
            if (number == null) {
              return 'Please enter a valid number';
            }
            if (input.validationRules != null) {
              if (input.validationRules!.containsKey('min') &&
                  number < input.validationRules!['min']) {
                return 'Value must be at least ${input.validationRules!['min']}';
              }
              if (input.validationRules!.containsKey('max') &&
                  number > input.validationRules!['max']) {
                return 'Value must be at most ${input.validationRules!['max']}';
              }
            }
            return null;
          },
          onSaved: (value) {
            _inputValues[input.id] = num.tryParse(value!);
          },
        );
      case InputType.text:
        return TextFormField(
          initialValue: _inputValues[input.id]?.toString(),
          decoration: InputDecoration(
            labelText: input.label,
            suffixText: input.unit,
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
            Text(input.label, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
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
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Result',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'Score: ${output.value}',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(
              output.interpretation,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ],
        ),
      ),
    );
  }
}