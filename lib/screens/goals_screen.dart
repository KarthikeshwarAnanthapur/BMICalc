import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../providers/bmi_provider.dart';

class GoalsScreen extends StatefulWidget {
  const GoalsScreen({Key? key}) : super(key: key);

  @override
  State<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends State<GoalsScreen> {
  final _weightController = TextEditingController();
  final _bmiController = TextEditingController();

  @override
  void dispose() {
    _weightController.dispose();
    _bmiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bmiProvider = Provider.of<BmiProvider>(context);
    final themeProvider = Provider.of<ThemeProvider>(context);
    final theme = Theme.of(context);
    final isMetric = themeProvider.isMetric;

    final goal = bmiProvider.goal;
    final history = bmiProvider.history;

    // Determine current & baseline states
    double? currentWeight;
    double? currentBmi;
    double? baselineWeight;

    if (history.isNotEmpty) {
      currentWeight = history.first.weight; // latest entry is first
      currentBmi = history.first.bmi;
      baselineWeight = history.last.weight; // oldest entry is last
    }

    double progressPercent = 0.0;
    double remainingWeight = 0.0;
    bool isGainGoal = false;

    if (goal != null && currentWeight != null && baselineWeight != null) {
      final targetW = goal.targetWeight;
      isGainGoal = targetW > baselineWeight;

      if (isGainGoal) {
        // Goal: Gain weight
        if (currentWeight >= targetW) {
          progressPercent = 1.0;
        } else {
          final totalToGain = targetW - baselineWeight;
          if (totalToGain > 0) {
            final gainedSoFar = currentWeight - baselineWeight;
            progressPercent = (gainedSoFar / totalToGain).clamp(0.0, 1.0);
          } else {
            progressPercent = 1.0;
          }
        }
        remainingWeight = (targetW - currentWeight).clamp(0.0, double.infinity);
      } else {
        // Goal: Lose weight
        if (currentWeight <= targetW) {
          progressPercent = 1.0;
        } else {
          final totalToLose = baselineWeight - targetW;
          if (totalToLose > 0) {
            final lostSoFar = baselineWeight - currentWeight;
            progressPercent = (lostSoFar / totalToLose).clamp(0.0, 1.0);
          } else {
            progressPercent = 1.0;
          }
        }
        remainingWeight = (currentWeight - targetW).clamp(0.0, double.infinity);
      }
    }

    // Convert values for display
    final displayTargetWeight = goal != null
        ? (isMetric ? goal.targetWeight : goal.targetWeight * 2.20462)
        : 0.0;
    final displayRemainingWeight = isMetric ? remainingWeight : remainingWeight * 2.20462;
    final displayCurrentWeight = currentWeight != null
        ? (isMetric ? currentWeight : currentWeight * 2.20462)
        : 0.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'GOAL TRACKER',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (goal == null) ...[
                // Set Goal Empty State
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      children: [
                        Icon(
                          Icons.flag_outlined,
                          size: 64,
                          color: theme.colorScheme.primary.withOpacity(0.6),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'No Goal Set Yet',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Set your target weight and BMI goals to start tracking your progress!',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: theme.colorScheme.secondary.withOpacity(0.7),
                          ),
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () => _showSetGoalDialog(context, bmiProvider, themeProvider),
                          child: const Text('SET A NEW GOAL'),
                        ),
                      ],
                    ),
                  ),
                ),
              ] else ...[
                // Goal Dashboard
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      children: [
                        // Progress ring
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            SizedBox(
                              height: 160,
                              width: 160,
                              child: CircularProgressIndicator(
                                value: progressPercent,
                                strokeWidth: 12,
                                backgroundColor: theme.colorScheme.primary.withOpacity(0.12),
                                color: theme.colorScheme.primary,
                                strokeCap: StrokeCap.round,
                              ),
                            ),
                            Column(
                              children: [
                                Text(
                                  '${(progressPercent * 100).toStringAsFixed(0)}%',
                                  style: TextStyle(
                                    fontSize: 36,
                                    fontWeight: FontWeight.w900,
                                    color: theme.colorScheme.primary,
                                  ),
                                ),
                                Text(
                                  'Completed',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: theme.colorScheme.secondary.withOpacity(0.8),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),

                        // Stats grid
                        Row(
                          children: [
                            Expanded(
                              child: _buildGoalMiniCard(
                                context,
                                label: 'Target Weight',
                                value: '${displayTargetWeight.toStringAsFixed(1)} ${isMetric ? 'kg' : 'lbs'}',
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildGoalMiniCard(
                                context,
                                label: 'Target BMI',
                                value: goal.targetBmi.toStringAsFixed(1),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Progress explanation
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.secondaryContainer.withOpacity(0.4),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                isGainGoal ? 'WEIGHT TO GAIN' : 'WEIGHT TO LOSE',
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: theme.colorScheme.secondary,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '${displayRemainingWeight.toStringAsFixed(1)} ${isMetric ? 'kg' : 'lbs'} remaining',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 8),
                              LinearProgressIndicator(
                                value: progressPercent,
                                backgroundColor: theme.colorScheme.primary.withOpacity(0.1),
                                color: theme.colorScheme.primary,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                currentWeight != null
                                    ? 'Current weight: ${displayCurrentWeight.toStringAsFixed(1)} ${isMetric ? 'kg' : 'lbs'}'
                                    : 'No logs calculated yet',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: theme.colorScheme.secondary.withOpacity(0.7),
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Edit Goal trigger
                        OutlinedButton.icon(
                          onPressed: () => _showSetGoalDialog(context, bmiProvider, themeProvider),
                          icon: const Icon(Icons.edit),
                          label: const Text('MODIFY GOAL TARGETS'),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size.fromHeight(48),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGoalMiniCard(
    BuildContext context, {
    required String label,
    required String value,
  }) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.dividerColor.withOpacity(0.12)),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: theme.colorScheme.secondary.withOpacity(0.7),
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  void _showSetGoalDialog(
    BuildContext context,
    BmiProvider bmiProvider,
    ThemeProvider themeProvider,
  ) {
    final isMetric = themeProvider.isMetric;
    final currentGoal = bmiProvider.goal;

    // Prepopulate inputs if goal exists
    if (currentGoal != null) {
      double displayWeight = isMetric
          ? currentGoal.targetWeight
          : currentGoal.targetWeight * 2.20462;
      _weightController.text = displayWeight.toStringAsFixed(1);
      _bmiController.text = currentGoal.targetBmi.toStringAsFixed(1);
    } else if (bmiProvider.history.isNotEmpty) {
      // Fallback: prepopulate with current latest weight and BMI
      final latest = bmiProvider.history.first;
      double displayWeight = isMetric ? latest.weight : latest.weight * 2.20462;
      _weightController.text = displayWeight.toStringAsFixed(1);
      _bmiController.text = '22.0';
    }

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Set Goals'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _weightController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: 'Target Weight (${isMetric ? 'kg' : 'lbs'})',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _bmiController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Target BMI',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('CANCEL'),
            ),
            TextButton(
              onPressed: () async {
                final wInput = double.tryParse(_weightController.text);
                final bmiInput = double.tryParse(_bmiController.text);

                if (wInput == null || bmiInput == null || wInput <= 0 || bmiInput <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Please enter valid numeric goals'),
                      backgroundColor: Colors.redAccent,
                    ),
                  );
                  return;
                }

                // Convert to metric if imperial is used
                final weightMetric = isMetric ? wInput : wInput / 2.20462;

                await bmiProvider.setGoal(
                  targetWeight: double.parse(weightMetric.toStringAsFixed(1)),
                  targetBmi: double.parse(bmiInput.toStringAsFixed(1)),
                );

                if (context.mounted) {
                  Navigator.pop(context);
                }
              },
              child: const Text('SAVE GOALS'),
            ),
          ],
        );
      },
    );
  }
}
