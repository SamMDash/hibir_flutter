import 'package:flutter/material.dart';
import '../models/calculator_model.dart';

class CalculatorProvider with ChangeNotifier {
  final ClinicalCalculator calculator;
  late Map<String, dynamic> _inputValues;
  dynamic _output;

  CalculatorProvider(this.calculator) {
    _inputValues = {
      for (var input in calculator.inputs) input.id: input.defaultValue
    };
  }

  Map<String, dynamic> get inputValues => _inputValues;
  dynamic get output => _output;

  void setInputValue(String id, dynamic value) {
    _inputValues[id] = value;
    notifyListeners();
  }

  void calculate() {
    _output = calculator.calculate(_inputValues);
    notifyListeners();
  }

  void reset() {
    _inputValues = {
      for (var input in calculator.inputs) input.id: input.defaultValue
    };
    _output = null;
    notifyListeners();
  }
}