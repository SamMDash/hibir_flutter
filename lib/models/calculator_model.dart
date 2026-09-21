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

  /// Warning rules for physiologically unusual values that still fall within
  /// strict min/max bounds (e.g. {'warnMin': 40, 'warnMax': 140, 'message': 'Physiologically unusual'}).
  final Map<String, dynamic>? warningRules;

  /// Optional clinical guidance or conversion hint (e.g., '1 mmol/L = 18 mg/dL').
  final String? helperText;

  const CalculatorInput({
    required this.id,
    required this.label,
    required this.type,
    this.unit,
    this.options,
    this.defaultValue,
    this.validationRules,
    this.warningRules,
    this.helperText,
  });
}

/// Represents the output of a clinical calculator with patient safety metadata.
class CalculatorOutput {
  final String value;
  final String interpretation;
  final String? whatItMeans;
  final List<String>? doNotUseWhen;
  final List<String>? monitor;
  final List<String>? redFlags;

  /// Prominent emergency escalation instruction for unstable patients.
  final String? emergencyEscalation;

  /// Whether this result indicates an immediate life-threatening emergency.
  final bool isEmergency;

  const CalculatorOutput({
    required this.value,
    required this.interpretation,
    this.whatItMeans,
    this.doNotUseWhen,
    this.monitor,
    this.redFlags,
    this.emergencyEscalation,
    this.isEmergency = false,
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
/// safety metadata, and test vectors, as per the roadmap.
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

  /// Whether this calculator governs high-stakes interventions (e.g. insulin,
  /// vasopressors, resuscitation fluids, MgSO4) requiring a review-before-use gate.
  final bool isHighRisk;

  /// Clinical safety warnings and prerequisite checks displayed before calculation.
  final List<String> safetyWarnings;

  /// Explicit warning against false reassurance from low or normal scores.
  final String? falseReassuranceWarning;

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
    this.isHighRisk = false,
    this.safetyWarnings = const [],
    this.falseReassuranceWarning,
  });
}