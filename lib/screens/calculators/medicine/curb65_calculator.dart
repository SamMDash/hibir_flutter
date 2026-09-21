import 'package:flutter/material.dart';
import 'package:hibir/data/calculators/curb65_calculator_def.dart';
import 'package:hibir/screens/calculators/calculator_screen.dart';

class Curb65Calculator extends StatelessWidget {
  const Curb65Calculator({super.key});

  @override
  Widget build(BuildContext context) {
    return CalculatorScreen(calculator: curb65CalculatorDef);
  }
}