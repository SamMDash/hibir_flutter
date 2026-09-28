import 'package:flutter/material.dart';
import '../constants/theme.dart';
import 'history_screen.dart';
import 'calculators/obgyn/gestational_age_calculator.dart';
import 'calculators/obgyn/bishop_score_calculator.dart';
import 'calculators/obgyn/mgso4_protocol_calculator.dart';
import '../widgets/universal_search_delegate.dart';
import '../widgets/calendar_converter_sheet.dart';

class ObGynScreen extends StatelessWidget {
  const ObGynScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ObGyn Toolkit'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.search_rounded),
            tooltip: 'Universal Clinical Search',
            onPressed: () => showSearch(
              context: context,
              delegate: UniversalSearchDelegate(context),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.calendar_month_outlined),
            tooltip: 'Dual Calendar Converter',
            onPressed: () => CalendarConverterSheet.show(context),
          ),
          IconButton(
            icon: const Icon(Icons.history_rounded),
            tooltip: 'ObGyn History',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    const HistoryScreen(module: 'obgyn', moduleName: 'ObGyn'),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        children: [
          // ── 1. Gestational Age & EDD Calculator ──────────────────
          _buildCalculatorCard(
            context,
            icon: Icons.calendar_month_rounded,
            title: 'Gestational Age & EDD Calculator',
            subtitle:
                'LNMP (ዓ.ም.) dating, early ultrasound correlation & trimester breakdown',
            badge: 'Ethiopian Calendar',
            badgeColor: AppTheme.obgynColor,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const GestationalAgeCalculator(),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // ── 2. Bishop Score ──────────────────────────────────────
          _buildCalculatorCard(
            context,
            icon: Icons.assignment_rounded,
            title: 'Bishop Score',
            subtitle:
                'Cervical ripening assessment & labor induction readiness',
            badge: 'ACOG / WHO',
            badgeColor: const Color(0xFF0284C7),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const BishopScoreCalculator(),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // ── 3. MgSO₄ Eclampsia Protocol ──────────────────────────
          _buildCalculatorCard(
            context,
            icon: Icons.medical_services_rounded,
            title: 'MgSO₄ Eclampsia Protocol',
            subtitle:
                'Pritchard & Zuspan regimens, toxicity checklist & antidote protocol',
            badge: 'High Alert',
            badgeColor: const Color(0xFFDC2626),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const MgSO4ProtocolCalculator(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCalculatorCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required String badge,
    required Color badgeColor,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          decoration: BoxDecoration(
            color: isDark ? cs.surfaceContainerHigh : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: cs.outlineVariant.withValues(alpha: isDark ? 0.25 : 0.6),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppTheme.obgynColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: AppTheme.obgynColor, size: 26),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: cs.onSurfaceVariant,
                        fontSize: 12,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: badgeColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        badge,
                        style: TextStyle(
                          color: badgeColor,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Icon(
                Icons.chevron_right_rounded,
                color: cs.onSurfaceVariant,
                size: 24,
              ),
            ],
          ),
        ),
      ),
    );
  }
}