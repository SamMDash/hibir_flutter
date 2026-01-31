import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/ethiopian_date.dart';
import '../utils/ga_calculator.dart';
import '../widgets/ethiopian_calendar_picker.dart';

class ObGynScreen extends StatelessWidget {
  const ObGynScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => ObGynProvider(),
      child: const ObGynView(),
    );
  }
}

class ObGynView extends StatelessWidget {
  const ObGynView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Theme.of(context).colorScheme.primary,
                Theme.of(context).colorScheme.primaryContainer,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        elevation: 2,
        centerTitle: true,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.pregnant_woman, color: Colors.white),
            ),
            const SizedBox(width: 12),
            Text(
              'ObGyn Calculator',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
      body: Consumer<ObGynProvider>(
        builder: (context, provider, child) {
          return ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            children: [
              // Header Card with description
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: Theme.of(
                    context,
                  ).colorScheme.primaryContainer.withValues(alpha: 0.3),
                  border: Border.all(
                    color: Theme.of(
                      context,
                    ).colorScheme.primary.withValues(alpha: 0.2),
                    width: 1.5,
                  ),
                ),
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Theme.of(
                          context,
                        ).colorScheme.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.pregnant_woman,
                        color: Theme.of(context).colorScheme.primary,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Gestational Age & EDD Calculator',
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Calculate based on LNMP or early ultrasound',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: Theme.of(
                                    context,
                                  ).textTheme.bodyMedium?.color,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              // LNMP Section
              _buildSectionCard(
                context,
                icon: Icons.calendar_today,
                title: 'Last Normal Menstrual Period',
                subtitle: 'Required for LNMP-based calculation',
                child: Column(
                  children: [
                    EthiopianCalendarPicker(
                      buttonText: 'Select LNMP Date',
                      showSelectedDate: true,
                      initialDate: provider.lnmp ?? EthiopianDate.now(),
                      onDateSelected: (date) => provider.setLnmp(date),
                    ),
                    if (provider.lnmp != null) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color: Theme.of(
                            context,
                          ).colorScheme.primary.withValues(alpha: 0.08),
                          border: Border.all(
                            color: Theme.of(
                              context,
                            ).colorScheme.primary.withValues(alpha: 0.15),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.check_circle,
                              color: Theme.of(context).colorScheme.primary,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'LNMP: ${provider.lnmp}',
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 18),
              // Ultrasound Section
              _buildSectionCard(
                context,
                icon: Icons.medical_services,
                title: 'Early Ultrasound Dating',
                subtitle: 'Optional: For comparison and accuracy',
                child: Column(
                  children: [
                    EthiopianCalendarPicker(
                      buttonText: 'Select U/S Date',
                      showSelectedDate: true,
                      initialDate: provider.usDate ?? EthiopianDate.now(),
                      onDateSelected: (date) => provider.setUsDate(date),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _buildInputField(
                            context,
                            label: 'Weeks',
                            value: provider.usWeeks.toString(),
                            icon: Icons.schedule,
                            onTap: () =>
                                _showWeeksBottomSheet(context, provider),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildInputField(
                            context,
                            label: 'Days',
                            value: provider.usDays.toString(),
                            icon: Icons.access_time,
                            onTap: () =>
                                _showDaysBottomSheet(context, provider),
                          ),
                        ),
                      ],
                    ),
                    if (provider.usDate != null) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color: Colors.orange.withValues(alpha: 0.08),
                          border: Border.all(
                            color: Colors.orange.withValues(alpha: 0.15),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.check_circle,
                              color: Colors.orange.shade600,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'U/S: ${provider.usDate} at ${provider.usWeeks}w ${provider.usDays}d',
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(fontWeight: FontWeight.w600),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (provider.results != null) ...[
                const SizedBox(height: 22),
                // Results Card with gradient background
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    gradient: LinearGradient(
                      colors: [
                        Theme.of(
                          context,
                        ).colorScheme.primaryContainer.withValues(alpha: 0.4),
                        Theme.of(
                          context,
                        ).colorScheme.primary.withValues(alpha: 0.1),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    border: Border.all(
                      color: Theme.of(
                        context,
                      ).colorScheme.primary.withValues(alpha: 0.2),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Theme.of(
                          context,
                        ).colorScheme.primary.withValues(alpha: 0.08),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      // Header with icon and title
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Theme.of(
                                context,
                              ).colorScheme.primary.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              Icons.check_circle_outline,
                              color: Theme.of(context).colorScheme.primary,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Pregnancy Results',
                                  style: Theme.of(context).textTheme.titleLarge
                                      ?.copyWith(fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  (provider.lnmp != null &&
                                          provider.usDate != null)
                                      ? 'Based on LNMP and early U/S'
                                      : (provider.usDate != null)
                                      ? 'Based on early U/S'
                                      : 'Based on your LNMP date',
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(
                                        color: Theme.of(
                                          context,
                                        ).textTheme.bodyMedium?.color,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      if (provider.results!.containsKey('error')) ...[
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            color: Colors.red.withValues(alpha: 0.1),
                            border: Border.all(
                              color: Colors.red.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.error_outline,
                                color: Colors.red,
                                size: 24,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  provider.results!['error']!,
                                  style: TextStyle(
                                    color: Colors.red.shade700,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ] else ...[
                        if (provider.lnmp != null &&
                            provider.usDate != null) ...[
                          Text(
                            'LNMP-based Calculation',
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: _buildInfoCard(
                                  'Current GA',
                                  provider.results!['lnmp_currentGA'] ?? 'N/A',
                                  Icons.bar_chart,
                                  Theme.of(context).colorScheme.primary,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _buildInfoCard(
                                  'Stage',
                                  provider.results!['lnmp_currentStage'] ??
                                      'N/A',
                                  Icons.info,
                                  const Color(0xFF7C3AED),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: _buildInfoCard(
                                  'EDD',
                                  provider.results!['lnmp_edd'] ?? 'N/A',
                                  Icons.event,
                                  const Color(0xFF7C3AED),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _buildInfoCard(
                                  'Conception',
                                  provider.results!['lnmp_conceptionDate'] ??
                                      'N/A',
                                  Icons.favorite,
                                  const Color(0xFFEC4899),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          Divider(color: Colors.grey.shade300),
                          const SizedBox(height: 20),
                          Text(
                            'U/S-based Calculation',
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.orange.shade600,
                                ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: _buildInfoCard(
                                  'Current GA',
                                  provider.results!['us_currentGA'] ?? 'N/A',
                                  Icons.bar_chart,
                                  Colors.orange.shade600,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _buildInfoCard(
                                  'Stage',
                                  provider.results!['us_currentStage'] ?? 'N/A',
                                  Icons.info,
                                  const Color(0xFF7C3AED),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: _buildInfoCard(
                                  'EDD',
                                  provider.results!['us_edd'] ?? 'N/A',
                                  Icons.event,
                                  const Color(0xFF7C3AED),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _buildInfoCard(
                                  'Conception',
                                  provider.results!['us_conceptionDate'] ??
                                      'N/A',
                                  Icons.favorite,
                                  const Color(0xFFEC4899),
                                ),
                              ),
                            ],
                          ),
                          if (provider.results!.containsKey(
                            'recommendation',
                          )) ...[
                            const SizedBox(height: 20),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                color: Colors.amber.withValues(alpha: 0.1),
                                border: Border.all(
                                  color: Colors.amber.withValues(alpha: 0.3),
                                ),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(
                                    Icons.lightbulb_outline,
                                    color: Colors.amber.shade700,
                                    size: 24,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      provider.results!['recommendation'] ?? '',
                                      style: TextStyle(
                                        color: Colors.amber.shade800,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13,
                                        height: 1.4,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ] else if (provider.usDate != null) ...[
                          Text(
                            'U/S-based Calculation',
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.orange.shade600,
                                ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: _buildInfoCard(
                                  'Current GA',
                                  provider.results!['us_currentGA'] ?? 'N/A',
                                  Icons.bar_chart,
                                  Colors.orange.shade600,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _buildInfoCard(
                                  'Stage',
                                  provider.results!['us_currentStage'] ?? 'N/A',
                                  Icons.info,
                                  const Color(0xFF7C3AED),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: _buildInfoCard(
                                  'EDD',
                                  provider.results!['us_edd'] ?? 'N/A',
                                  Icons.event,
                                  const Color(0xFF7C3AED),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _buildInfoCard(
                                  'Conception',
                                  provider.results!['us_conceptionDate'] ??
                                      'N/A',
                                  Icons.favorite,
                                  const Color(0xFFEC4899),
                                ),
                              ),
                            ],
                          ),
                        ] else ...[
                          Text(
                            'LNMP-based Calculation',
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: _buildInfoCard(
                                  'Current GA',
                                  provider.results!['lnmp_currentGA'] ??
                                      provider.results!['currentGA'] ??
                                      'N/A',
                                  Icons.bar_chart,
                                  Theme.of(context).colorScheme.primary,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _buildInfoCard(
                                  'Stage',
                                  provider.results!['lnmp_currentStage'] ??
                                      provider.results!['currentStage'] ??
                                      'N/A',
                                  Icons.info,
                                  const Color(0xFF7C3AED),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: _buildInfoCard(
                                  'EDD',
                                  provider.results!['lnmp_edd'] ??
                                      provider.results!['edd'] ??
                                      'N/A',
                                  Icons.event,
                                  const Color(0xFF7C3AED),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _buildInfoCard(
                                  'Conception',
                                  provider.results!['lnmp_conceptionDate'] ??
                                      provider.results!['conceptionDate'] ??
                                      'N/A',
                                  Icons.favorite,
                                  const Color(0xFFEC4899),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ],
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  // Helper widget to build section cards
  Widget _buildSectionCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Widget child,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Theme.of(context).cardColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Theme.of(
                    context,
                  ).colorScheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  icon,
                  color: Theme.of(context).colorScheme.primary,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  // Helper widget to build input field with icon
  Widget _buildInputField(
    BuildContext context, {
    required String label,
    required String value,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: Theme.of(context).inputDecorationTheme.fillColor,
          border: Border.all(
            color:
                Theme.of(
                  context,
                ).inputDecorationTheme.enabledBorder?.borderSide.color ??
                Colors.grey.shade300,
            width: 1.5,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  icon,
                  size: 18,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey.shade600,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              value,
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  // Show weeks picker
  void _showWeeksBottomSheet(BuildContext context, ObGynProvider provider) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 16),
              Text(
                'Select Weeks',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ListView.builder(
                  itemCount: 45,
                  itemBuilder: (context, index) {
                    return ListTile(
                      title: Text('$index weeks'),
                      selected: provider.usWeeks == index,
                      onTap: () {
                        provider.setUsWeeks(index);
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  // Show days picker
  void _showDaysBottomSheet(BuildContext context, ObGynProvider provider) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 16),
              Text(
                'Select Days',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ListView.builder(
                  itemCount: 7,
                  itemBuilder: (context, index) {
                    return ListTile(
                      title: Text('$index days'),
                      selected: provider.usDays == index,
                      onTap: () {
                        provider.setUsDays(index);
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  Widget _buildInfoCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.2), width: 1),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[600],
                    letterSpacing: 0.5,
                    fontFamily: 'Nyala',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF1F2937),
              fontFamily: 'Nyala',
            ),
          ),
        ],
      ),
    );
  }
}

class ObGynProvider extends ChangeNotifier {
  EthiopianDate? _lnmp;

  EthiopianDate? _usDate;
  int _usWeeks = 0;
  int _usDays = 0;
  Map<String, String>? _results;

  EthiopianDate? get lnmp => _lnmp;
  EthiopianDate? get usDate => _usDate;
  int get usWeeks => _usWeeks;
  int get usDays => _usDays;
  Map<String, String>? get results => _results;

  void setLnmp(EthiopianDate date) {
    _lnmp = date;
    _results = null; // Clear previous results
    notifyListeners();
    // Auto-calculate when LNMP is set
    calculateGA();
  }

  void setUsDate(EthiopianDate date) {
    _usDate = date;
    _results = null;
    notifyListeners();
    calculateGA();
  }

  void setUsWeeks(int w) {
    _usWeeks = w;
    _results = null;
    notifyListeners();
    calculateGA();
  }

  void setUsDays(int d) {
    _usDays = d;
    _results = null;
    notifyListeners();
    calculateGA();
  }

  void calculateGA() {
    try {
      final Map<String, String> out = {};

      // LNMP-based (if LNMP provided)
      if (_lnmp != null) {
        final gaLnmp = GAUtils.calculateGA(_lnmp!, null);
        if (gaLnmp != null) {
          out['lnmp_currentGA'] = '${gaLnmp.weeks}w ${gaLnmp.daysInWeek}d';
          out['lnmp_edd'] = _lnmp!.addDays(280).toString();
          out['lnmp_conceptionDate'] = _lnmp!.addDays(14).toString();
          out['lnmp_currentStage'] = gaLnmp.trimester;
        } else {
          out['lnmp_error'] = 'Invalid LNMP date (cannot be in the future)';
        }
      }

      // U/S-based (if U/S provided)
      if (_usDate != null) {
        final gaUs = GAUtils.calculateGAFromUltrasound(
          _usDate!,
          _usWeeks,
          _usDays,
          null,
        );
        if (gaUs != null) {
          final eddUs = GAUtils.calculateEDDFromUltrasound(
            _usDate!,
            _usWeeks,
            _usDays,
          );
          final derivedLnmp = EthiopianDate.fromFixed(
            _usDate!.fixed - (_usWeeks * 7 + _usDays),
          );
          out['us_currentGA'] = '${gaUs.weeks}w ${gaUs.daysInWeek}d';
          out['us_edd'] = eddUs.toString();
          out['us_conceptionDate'] = derivedLnmp.addDays(14).toString();
          out['us_currentStage'] = gaUs.trimester;
        } else {
          out['us_error'] = 'Invalid ultrasound data';
        }
      }

      // Recommendation when both are provided and valid
      if (_lnmp != null &&
          _usDate != null &&
          !out.containsKey('lnmp_error') &&
          !out.containsKey('us_error')) {
        try {
          final gaLnmp = GAUtils.calculateGA(_lnmp!, null);
          if (gaLnmp != null) {
            // Calculate GA at ultrasound scan date from LNMP
            final gaAtScanFromLnmp = GAUtils.calculateGA(_lnmp!, _usDate);
            if (gaAtScanFromLnmp != null) {
              final lnmpGAAtScan =
                  gaAtScanFromLnmp.weeks * 7 + gaAtScanFromLnmp.daysInWeek;
              final usGAAtScan = _usWeeks * 7 + _usDays;

              // The difference between LNMP-based GA and US GA at scan date
              final diff = (lnmpGAAtScan - usGAAtScan).abs();

              // Use LNMP-based GA at scan to determine margin of error
              final margin = GAUtils.ultrasoundMarginDays(
                gaAtScanFromLnmp.weeks,
              );
              final parameter = GAUtils.getMeasurementParameter(
                gaAtScanFromLnmp.weeks,
              );

              // Build detailed recommendation
              if (diff > margin) {
                out['recommendation'] =
                    'Recommendation: Use Early Ultrasound dating\n\n'
                    'At early scan date:\n'
                    '• LNMP-based GA: ${gaAtScanFromLnmp.weeks}w ${gaAtScanFromLnmp.daysInWeek}d\n'
                    '• U/S-based GA: ${_usWeeks}w ${_usDays}d\n'
                    '• Difference: $diff days\n'
                    '• Margin of error: $margin days ($parameter)\n\n'
                    'Since the difference ($diff days) is GREATER than '
                    'the margin of error ($margin days), ultrasound dating should be used.';
              } else {
                out['recommendation'] =
                    'Recommendation: LNMP dating is acceptable\n\n'
                    'At early scan date:\n'
                    '• LNMP-based GA: ${gaAtScanFromLnmp.weeks}w ${gaAtScanFromLnmp.daysInWeek}d\n'
                    '• U/S-based GA: ${_usWeeks}w ${_usDays}d\n'
                    '• Difference: $diff days\n'
                    '• Margin of error: $margin days ($parameter)\n\n'
                    'Since the difference ($diff days) is LESS THAN OR EQUAL to '
                    'the margin of error ($margin days), both methods are concordant. LNMP dating can be used, '
                    'but if LNMP recall is uncertain, prefer ultrasound dating.';
              }
            }
          }
        } catch (e) {
          // ignore recommendation on error
        }
      }

      if (out.isEmpty) {
        out['error'] = 'Select LNMP and/or early U/S to calculate';
      }

      _results = out;
      notifyListeners();
    } catch (e) {
      _results = {'error': 'Error calculating: ${e.toString()}'};
      notifyListeners();
    }
  }
}
