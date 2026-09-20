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

              const SizedBox(height: 2),
              Text(firstLineRx, style: const TextStyle(fontSize: 13, height: 1.4)),
              const SizedBox(height: 8),
              const Text(
                'Alternative / Penicillin-Allergic Regimen:',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: AppTheme.accentOrange),
              ),
              const SizedBox(height: 2),
              Text(alternativeRx, style: const TextStyle(fontSize: 13, height: 1.4)),
              const SizedBox(height: 8),
              const Text(
                'Supportive Care & Monitoring:',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              ),
              const SizedBox(height: 2),
              Text(monitoring, style: const TextStyle(fontSize: 12, height: 1.4)),
            ],
          ),
        ),
      ],
    );
  }
}