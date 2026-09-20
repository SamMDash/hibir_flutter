import 'package:flutter/material.dart';
import 'content_metadata.dart';

/// Defines the type of input field for a calculator.
enum InputType {
  number,
  text,
  dropdown,
  toggle,
}

/// Represents a single input field in a clinical calculator.
class CalculatorInput {
  final String id;
  final String label;
  final InputType type;
  final String? unit;
  final List<String>? options; // For dropdowns
  final dynamic defaultValue;
  final Map<String, dynamic>? validationRules; // e.g., {'min': 0, 'max': 150}

  const CalculatorInput({
    required this.id,
    required this.label,
    required this.type,
    this.unit,
    this.options,
    this.defaultValue,
    this.validationRules,
  });
}

/// Represents the output of a clinical calculator.
class CalculatorOutput {
  final String value;
  final String interpretation;
  final String? whatItMeans;
  final List<String>? doNotUseWhen;
  final List<String>? monitor;
  final List<String>? redFlags;

  const CalculatorOutput({
    required this.value,
    required this.interpretation,
    this.whatItMeans,
    this.doNotUseWhen,
    this.monitor,
    this.redFlags,
  });
}

/// Represents a single test case for a clinical calculator.
class CalculatorTest {
  final String description;
  final Map<String, dynamic> inputs;
  final CalculatorOutput expectedOutput;

  const CalculatorTest({
    required this.description,
    required this.inputs,
    required this.expectedOutput,
  });
}

/// The shared contract for a clinical calculator, including its definition,
/// metadata, and test vectors, as per the roadmap.
class ClinicalCalculator {
  final String id;
  final String name;
  final String description;
  final IconData icon;
  final String module;
  final ContentMetadata metadata;
  final List<CalculatorInput> inputs;
  final Function(Map<String, dynamic>) calculate;
  final List<CalculatorTest> tests;

  const ClinicalCalculator({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.module,
    required this.metadata,
    required this.inputs,
    required this.calculate,
    required this.tests,
  });
}