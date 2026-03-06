import 'package:flutter/material.dart';
import '../../../constants/theme.dart';
import '../../../services/history_database.dart';
import '../../../models/history_entry.dart';
import '../../../data/calculator_registry.dart';

class PediatricDosingCalculator extends StatefulWidget {
  const PediatricDosingCalculator({super.key});

  @override
  State<PediatricDosingCalculator> createState() =>
      _PediatricDosingCalculatorState();
}

class _PediatricDosingCalculatorState extends State<PediatricDosingCalculator> {
  String? _selectedMedication;
  String _weight = '';
  String _age = '';
  String _patientId = '';

  final Map<String, Map<String, dynamic>> medications = {
    'acetaminophen': {
      'name': 'Acetaminophen (Paracetamol)',
      'dose': 15,
      'unit': 'mg/kg/dose',
      'frequency': 'Every 4–6 hours (max 5 doses/day)',
      'indication': 'Fever, pain',
      'ageMin': 3,
      'ageMax': 18,
    },
    'ibuprofen': {
      'name': 'Ibuprofen',
      'dose': 10,
      'unit': 'mg/kg/dose',
      'frequency': 'Every 6–8 hours (max 40 mg/kg/day)',
      'indication': 'Fever, pain, inflammation',
      'ageMin': 6,
      'ageMax': 18,
    },
    'amoxicillin': {
      'name': 'Amoxicillin (Oral)',
      'dose': 25,
      'unit': 'mg/kg/dose',
      'frequency': 'Three times daily',
      'indication': 'Infections (otitis media, UTI, etc.)',
      'ageMin': 0,
      'ageMax': 18,
    },
  };

  double? _calculateDose() {
    if (_selectedMedication == null || _weight.isEmpty) return null;
    final weight = double.tryParse(_weight);
    if (weight == null || weight <= 0) return null;
    final med = medications[_selectedMedication];
    if (med == null) return null;
    return weight * med['dose'];
  }

  void _saveToHistory() {
    if (_selectedMedication == null || _weight.isEmpty) return;
    final dose = _calculateDose();
    if (dose == null) return;

    final med = medications[_selectedMedication]!;
    final age = _age.isEmpty ? 'Unknown age' : '$_age years';
    final summary =
        '${med['name']}: ${dose.toStringAsFixed(1)} ${med['unit']} ($_weight kg, $age)';

    final entry = HistoryEntry(
      module: CalculatorModules.pediatrics,
      calculatorId: 'peds_dosing',
      title: '${med['name']} Dosing',
      summary: summary,
      patientId: _patientId.trim().isEmpty ? null : _patientId.trim(),
      detailsJson: null,
      createdAt: DateTime.now(),
    );

    HistoryDatabase.instance.insertEntry(entry).then((_) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Saved to history')));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dose = _calculateDose();

    return Scaffold(
      appBar: AppBar(title: const Text('Pediatric Drug Dosing'), elevation: 0),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Select Medication',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButton<String>(
                    isExpanded: true,
                    hint: const Text('Choose medication...'),
                    value: _selectedMedication,
                    items: medications.entries
                        .map(
                          (e) => DropdownMenuItem(
                            value: e.key,
                            child: Text(e.value['name']),
                          ),
                        )
                        .toList(),
                    onChanged: (v) => setState(() {
                      _selectedMedication = v;
                    }),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (_selectedMedication != null) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Patient Information',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      decoration: InputDecoration(
                        labelText: 'Patient ID / Initials (optional)',
                        hintText: 'e.g., AB-24',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onChanged: (v) => setState(() => _patientId = v),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      decoration: InputDecoration(
                        labelText: 'Weight (kg)',
                        hintText: 'e.g., 20',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      keyboardType: TextInputType.number,
                      onChanged: (v) => setState(() => _weight = v),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      decoration: InputDecoration(
                        labelText: 'Age (years, optional)',
                        hintText: 'e.g., 5',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      keyboardType: TextInputType.number,
                      onChanged: (v) => setState(() => _age = v),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Medication Details',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _InfoRow(
                      label: 'Indication',
                      value: medications[_selectedMedication]!['indication'],
                    ),
                    const SizedBox(height: 8),
                    _InfoRow(
                      label: 'Frequency',
                      value: medications[_selectedMedication]!['frequency'],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (dose != null)
              Card(
                color: theme.colorScheme.primaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Calculated Dose',
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${dose.toStringAsFixed(1)} ${medications[_selectedMedication]!['unit']}',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: _saveToHistory,
                              icon: const Icon(Icons.save_outlined, size: 18),
                              label: const Text('Save'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              )
            else if (_weight.isNotEmpty)
              Card(
                color: AppTheme.errorColor.withValues(alpha: 0.1),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'Enter a valid weight to calculate dose',
                    style: TextStyle(color: AppTheme.errorColor.withValues(alpha: 0.9)),
                  ),
                ),
              ),
          ],
          const SizedBox(height: 16),
          Card(
            color: AppTheme.warningColor.withValues(alpha: 0.1),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Disclaimer',
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Always verify doses with current guidelines and clinical judgment. This tool is for reference only.',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: theme.textTheme.bodySmall?.copyWith(fontSize: 10)),
        const SizedBox(height: 4),
        Text(
          value,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
