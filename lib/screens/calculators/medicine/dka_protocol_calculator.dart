import 'package:flutter/material.dart';
import 'package:hibir/data/calculators/dka_protocol_calculator_def.dart';
import 'package:hibir/screens/calculators/calculator_screen.dart';

class DkaProtocolCalculator extends StatelessWidget {
  const DkaProtocolCalculator({super.key});

  @override
  Widget build(BuildContext context) {
    return CalculatorScreen(calculator: dkaProtocolCalculatorDef);
  }
}