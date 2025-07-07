import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vibration/vibration.dart';
import '../models/ethiopian_date.dart';
import '../utils/ga_calculator.dart';
import '../widgets/ethiopian_calendar_picker.dart';

class ObGynProvider extends ChangeNotifier {
  EthiopianDate _lnmp = EthiopianDate.now();
  EthiopianDate? _dod;
  GACalculationResult? _ga;
  final bool _showLnmp = true;
  bool _showDod = false;

  EthiopianDate get lnmp => _lnmp;
  EthiopianDate? get dod => _dod;
  GACalculationResult? get ga => _ga;
  bool get showLnmp => _showLnmp;
  bool get showDod => _showDod;

  EthiopianDate get edd => GAUtils.calculateEDD(_lnmp);

  void setLnmp(EthiopianDate date) {
    _lnmp = date;
    _calculateGA();
    notifyListeners();
  }

  void setDod(EthiopianDate date) {
    _dod = date;
    _showDod = true;
    _calculateGA();
    notifyListeners();
  }

  void reset() {
    _lnmp = EthiopianDate.now();
    _dod = null;
    _showDod = false;
    _calculateGA();
    notifyListeners();
  }

  void _calculateGA() {
    _ga = GAUtils.calculateGA(_lnmp, _dod);
  }
}

class ObGynScreen extends StatelessWidget {
  const ObGynScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ObGynProvider(),
      child: const _ObGynContent(),
    );
  }
}

class _ObGynContent extends StatelessWidget {
  const _ObGynContent();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              theme.colorScheme.primary.withOpacity(0.05),
              theme.colorScheme.surface,
            ],
          ),
        ),
        child: RefreshIndicator(
          color: theme.colorScheme.primary,
          onRefresh: () async {
            final hasVibrator = await Vibration.hasVibrator();
            if (hasVibrator == true) {
              Vibration.vibrate(duration: 100);
            }
            if (context.mounted) {
              context.read<ObGynProvider>().reset();
            }
          },
          child: Consumer<ObGynProvider>(
            builder: (context, provider, child) {
              return SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 40),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      child: Column(
                        children: [
                          Icon(
                            Icons.pregnant_woman,
                            size: 48,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'EDD and GA Calculator',
                            style: theme.textTheme.headlineLarge?.copyWith(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    _buildNoteCard(context),
                    const SizedBox(height: 24),
                    _buildDatePickers(context, provider),
                    const SizedBox(height: 24),
                    _buildResultCards(context, provider),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildNoteCard(BuildContext context) {
    final theme = Theme.of(context);
    
    return Card(
      elevation: 4,
      shadowColor: theme.colorScheme.primary.withOpacity(0.2),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: [
              Colors.orange.shade50,
              Colors.orange.shade100,
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade200,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.info_outline,
                      color: Colors.orange.shade700,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Important Note',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.orange.shade700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                '*If you select a "Date of Delivery" (DOD) for a born child please '
                'refresh the page by swiping down to reset the data and start '
                'calculating the Gestational Age (GA) for the unborn child.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontSize: 14,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDatePickers(BuildContext context, ObGynProvider provider) {
    return Column(
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          child: EthiopianCalendarPicker(
            initialDate: provider.lnmp,
            onDateSelected: provider.setLnmp,
            buttonText: 'Select LNMP',
            showSelectedDate: provider.showLnmp,
          ),
        ),
        const SizedBox(height: 20),
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          child: EthiopianCalendarPicker(
            initialDate: provider.dod,
            onDateSelected: provider.setDod,
            buttonText: 'Select DOD',
            showSelectedDate: provider.showDod,
          ),
        ),
      ],
    );
  }

  Widget _buildResultCards(BuildContext context, ObGynProvider provider) {
    return Column(
      children: [
        _buildEddCard(context, provider.edd),
        const SizedBox(height: 16),
        _buildGaCard(context, provider.ga, provider.edd, provider.dod),
      ],
    );
  }

  Widget _buildEddCard(BuildContext context, EthiopianDate edd) {
    final theme = Theme.of(context);
    
    return Card(
      elevation: 6,
      shadowColor: theme.colorScheme.primary.withOpacity(0.3),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: [
              Colors.blue.shade50,
              Colors.blue.shade100,
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade200,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.blue.shade300.withOpacity(0.5),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.baby_changing_station,
                      color: Colors.blue.shade700,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      'ተጠባቂ የመውለጃ ቀን | EDD',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Nyala',
                        color: Colors.blue.shade800,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.blue.shade200),
                ),
                child: Text(
                  edd.toString(),
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontSize: 18,
                    fontFamily: 'Nyala',
                    color: Colors.blue.shade800,
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGaCard(BuildContext context, GACalculationResult? ga, EthiopianDate edd, EthiopianDate? dod) {
    final theme = Theme.of(context);
    
    return Card(
      elevation: 6,
      shadowColor: theme.colorScheme.primary.withOpacity(0.3),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: [
              Colors.green.shade50,
              Colors.green.shade100,
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.green.shade200,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.green.shade300.withOpacity(0.5),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.calendar_today,
                      color: Colors.green.shade700,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      'የእርግዝና ዕድሜ | GA',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Nyala',
                        color: Colors.green.shade800,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.green.shade200),
                ),
                child: _buildGaContent(context, ga, edd, dod),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGaContent(BuildContext context, GACalculationResult? ga, EthiopianDate edd, EthiopianDate? dod) {
    final theme = Theme.of(context);
    
    if (ga == null) {
      return Text(
        'መረጃው ትክክል አይደለም!',
        style: theme.textTheme.titleMedium?.copyWith(
          fontSize: 16,
          fontFamily: 'Nyala',
          color: Colors.red,
          fontWeight: FontWeight.w600,
        ),
        textAlign: TextAlign.center,
      );
    }

    if (ga.weeks < 0) {
      return Text(
        'እርጉዝ አይደሉም!',
        style: theme.textTheme.titleMedium?.copyWith(
          fontSize: 16,
          fontFamily: 'Nyala',
          color: Colors.red,
          fontWeight: FontWeight.w600,
        ),
        textAlign: TextAlign.center,
      );
    }

    return Column(
      children: [
        if (ga.diffInDays > 375) ...[
          Container(
            padding: const EdgeInsets.all(12),
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: Colors.red.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.red.shade200),
            ),
            child: Text(
              'Your Data is probably incorrect.',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontSize: 14,
                color: Colors.red.shade700,
                fontStyle: FontStyle.italic,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
        Text(
          'በወር፡ ${ga.months} ወር ከ ${ga.daysInMonth} ቀን',
          style: theme.textTheme.titleMedium?.copyWith(
            fontSize: 16,
            fontFamily: 'Nyala',
            color: Colors.green.shade800,
            fontWeight: FontWeight.w600,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          'በሳምንት፡ ${ga.weeks} ሳምንት ከ ${ga.daysInWeek} ቀን',
          style: theme.textTheme.titleMedium?.copyWith(
            fontSize: 16,
            fontFamily: 'Nyala',
            color: Colors.green.shade800,
            fontWeight: FontWeight.w600,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
