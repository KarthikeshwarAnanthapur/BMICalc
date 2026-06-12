import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/bmi_entry.dart';
import '../providers/theme_provider.dart';
import '../providers/bmi_provider.dart';
import '../widgets/circular_gauge.dart';

class ResultsScreen extends StatelessWidget {
  final BmiEntry entry;

  const ResultsScreen({Key? key, required this.entry}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final bmiProvider = Provider.of<BmiProvider>(context, listen: false);
    final theme = Theme.of(context);
    final isMetric = themeProvider.isMetric;

    // Convert display metrics if needed
    final heightText = isMetric
        ? '${entry.height.toStringAsFixed(1)} cm'
        : '${(entry.height / 2.54).toStringAsFixed(1)} in';
    final weightText = isMetric
        ? '${entry.weight.toStringAsFixed(1)} kg'
        : '${(entry.weight * 2.20462).toStringAsFixed(1)} lbs';

    // Color code categories
    Color categoryColor;
    switch (entry.category) {
      case 'Underweight':
        categoryColor = Colors.lightBlueAccent;
        break;
      case 'Normal':
        categoryColor = Colors.green;
        break;
      case 'Overweight':
        categoryColor = Colors.orangeAccent;
        break;
      case 'Obese':
      default:
        categoryColor = Colors.deepOrange;
        break;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('YOUR RESULT'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Gauge Card
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24.0, horizontal: 16.0),
                  child: Column(
                    children: [
                      CircularGauge(bmi: entry.bmi),
                      const SizedBox(height: 16),
                      Text(
                        'BMI SCORE',
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: theme.colorScheme.secondary,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        entry.bmi.toStringAsFixed(1),
                        style: TextStyle(
                          fontSize: 54,
                          fontWeight: FontWeight.w900,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                        decoration: BoxDecoration(
                          color: categoryColor.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: Text(
                          entry.category.toUpperCase(),
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: categoryColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Details Card
              Card(
                elevation: 1,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildDetailItem(
                        context,
                        title: 'Gender',
                        value: entry.gender,
                        icon: entry.gender == 'Male' ? Icons.male : Icons.female,
                      ),
                      _buildDetailItem(
                        context,
                        title: 'Age',
                        value: '${entry.age} yrs',
                        icon: Icons.calendar_today,
                      ),
                      _buildDetailItem(
                        context,
                        title: 'Height',
                        value: heightText,
                        icon: Icons.height,
                      ),
                      _buildDetailItem(
                        context,
                        title: 'Weight',
                        value: weightText,
                        icon: Icons.fitness_center,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Advice Card
              Card(
                color: theme.colorScheme.primaryContainer.withOpacity(0.3),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(color: theme.colorScheme.primary.withOpacity(0.1)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.lightbulb_outline, color: theme.colorScheme.primary),
                          const SizedBox(width: 8),
                          Text(
                            'HEALTH GUIDANCE',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: theme.colorScheme.primary,
                              letterSpacing: 1.1,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        bmiProvider.getAdviceForCategory(entry.category),
                        style: TextStyle(
                          fontSize: 15,
                          height: 1.5,
                          color: theme.colorScheme.onBackground.withOpacity(0.85),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Back to Home Button
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.secondaryContainer,
                  foregroundColor: theme.colorScheme.onSecondaryContainer,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: () {
                  Navigator.pop(context);
                },
                icon: const Icon(Icons.refresh),
                label: const Text(
                  'RE-CALCULATE',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailItem(
    BuildContext context, {
    required String title,
    required String value,
    required IconData icon,
  }) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Icon(icon, color: theme.colorScheme.primary, size: 24),
        const SizedBox(height: 6),
        Text(
          title,
          style: TextStyle(
            fontSize: 12,
            color: theme.colorScheme.secondary.withOpacity(0.7),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ],
    );
  }
}
