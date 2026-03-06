import 'package:flutter/material.dart';
import '../services/favorites_service.dart';
import '../data/calculator_registry.dart';
import '../constants/theme.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Favorite Calculators'), elevation: 0),
      body: ValueListenableBuilder<Set<String>>(
        valueListenable: FavoritesService.instance.favorites,
        builder: (context, favorites, _) {
          final favCalcs = CalculatorRegistry.all
              .where((c) => favorites.contains(c.id))
              .toList();

          if (favCalcs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.star_outline,
                    size: 48,
                    color: AppTheme.greyMedium,
                  ),
                  const SizedBox(height: 16),
                  Text('No favorites yet', style: theme.textTheme.bodyLarge),
                  const SizedBox(height: 8),
                  Text(
                    'Tap the star icon to add calculators',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: favCalcs.length,
            itemBuilder: (context, index) {
              final calc = favCalcs[index];
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 6),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: calc.color.withValues(alpha: 0.15),
                    child: Icon(calc.icon, color: calc.color),
                  ),
                  title: Text(calc.name),
                  subtitle: Text(calc.description),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => calc.builder(context),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
