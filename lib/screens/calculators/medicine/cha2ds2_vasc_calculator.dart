import 'package:flutter/material.dart';
import 'package:hibir/data/calculators/cha2ds2_vasc_calculator_def.dart';
import 'package:hibir/screens/calculators/calculator_screen.dart';

class CHA2DS2VAScCalculator extends StatelessWidget {
  const CHA2DS2VAScCalculator({super.key});

  @override
  Widget build(BuildContext context) {
    return CalculatorScreen(calculator: cha2ds2vascCalculatorDef);
  }
}