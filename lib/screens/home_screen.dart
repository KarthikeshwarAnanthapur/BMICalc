import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../providers/bmi_provider.dart';
import 'results_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _selectedGender = 'Male';
  double _height = 170.0; // metric base (cm)
  double _weight = 70.0;  // metric base (kg)
  int _age = 25;

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final bmiProvider = Provider.of<BmiProvider>(context, listen: false);
    final theme = Theme.of(context);
    final isMetric = themeProvider.isMetric;

    // Convert values if imperial is selected
    double displayHeight = isMetric ? _height : _height / 2.54; // cm to inches
    double displayWeight = isMetric ? _weight : _weight * 2.20462; // kg to lbs
    int feet = 0;
    int inches = 0;
    if (!isMetric) {
      feet = (displayHeight / 12).floor();
      inches = (displayHeight - (feet * 12)).round();
      if (inches == 12) {
        feet += 1;
        inches = 0;
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'BMICalculator',
          style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: 'Settings',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsScreen()),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Tagline Header
              Container(
                padding: const EdgeInsets.all(16.0),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [theme.colorScheme.primary, theme.colorScheme.secondary],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Track Better. Live Better.',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Find your body mass index and stay on track with your goals.',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Gender Selector
              Row(
                children: [
                  Expanded(
                    child: _buildGenderCard(
                      gender: 'Male',
                      icon: Icons.male,
                      color: Colors.blue,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildGenderCard(
                      gender: 'Female',
                      icon: Icons.female,
                      color: Colors.pink,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Height Card
              Card(
                elevation: 1,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Text(
                        'HEIGHT',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.secondary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (isMetric) ...[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              displayHeight.toStringAsFixed(1),
                              style: const TextStyle(
                                fontSize: 36,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Text(
                              'cm',
                              style: TextStyle(fontSize: 16),
                            ),
                          ],
                        ),
                        Slider(
                          value: displayHeight,
                          min: 100,
                          max: 220,
                          onChanged: (val) {
                            setState(() {
                              _height = val;
                            });
                          },
                        ),
                      ] else ...[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              "$feet' $inches\"",
                              style: const TextStyle(
                                fontSize: 36,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Text(
                              'ft/in',
                              style: TextStyle(fontSize: 16),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                children: [
                                  Text('Feet (${feet} ft)', style: TextStyle(fontSize: 12, color: theme.colorScheme.secondary)),
                                  Slider(
                                    value: feet.clamp(3, 7).toDouble(),
                                    min: 3,
                                    max: 7,
                                    divisions: 4,
                                    label: '$feet ft',
                                    onChanged: (val) {
                                      setState(() {
                                        double newInches = val.round() * 12.0 + inches;
                                        _height = newInches * 2.54;
                                      });
                                    },
                                  ),
                                ],
                              ),
                            ),
                            Expanded(
                              child: Column(
                                children: [
                                  Text('Inches (${inches} in)', style: TextStyle(fontSize: 12, color: theme.colorScheme.secondary)),
                                  Slider(
                                    value: inches.clamp(0, 11).toDouble(),
                                    min: 0,
                                    max: 11,
                                    divisions: 11,
                                    label: '$inches in',
                                    onChanged: (val) {
                                      setState(() {
                                        double newInches = feet * 12.0 + val.round();
                                        _height = newInches * 2.54;
                                      });
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Weight and Age Row
              Row(
                children: [
                  Expanded(
                    child: _buildCounterCard(
                      title: 'WEIGHT (${isMetric ? 'kg' : 'lbs'})',
                      value: displayWeight.round(),
                      onDecrement: () {
                        setState(() {
                          if (isMetric) {
                            if (_weight > 30) _weight--;
                          } else {
                            double lbs = _weight * 2.20462;
                            if (lbs > 60) {
                              lbs--;
                              _weight = lbs / 2.20462;
                            }
                          }
                        });
                      },
                      onIncrement: () {
                        setState(() {
                          if (isMetric) {
                            if (_weight < 200) _weight++;
                          } else {
                            double lbs = _weight * 2.20462;
                            if (lbs < 440) {
                              lbs++;
                              _weight = lbs / 2.20462;
                            }
                          }
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildCounterCard(
                      title: 'AGE',
                      value: _age,
                      onDecrement: () {
                        if (_age > 1) {
                          setState(() {
                            _age--;
                          });
                        }
                      },
                      onIncrement: () {
                        if (_age < 120) {
                          setState(() {
                            _age++;
                          });
                        }
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Calculate Button
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.primary,
                  foregroundColor: theme.colorScheme.onPrimary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: () async {
                  // Validate inputs
                  if (_height < 30 || _weight < 10) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Please enter valid height and weight values'),
                        backgroundColor: Colors.redAccent,
                      ),
                    );
                    return;
                  }

                  // Perform BMI Calculation and add log entry
                  final entry = await bmiProvider.addBmiEntry(
                    weight: double.parse(_weight.toStringAsFixed(1)),
                    height: double.parse(_height.toStringAsFixed(1)),
                    age: _age,
                    gender: _selectedGender,
                  );

                  // Navigate to Results page
                  if (mounted) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ResultsScreen(entry: entry),
                      ),
                    );
                  }
                },
                child: const Text(
                  'CALCULATE BMI',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.1,
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGenderCard({
    required String gender,
    required IconData icon,
    required Color color,
  }) {
    final isSelected = _selectedGender == gender;
    final theme = Theme.of(context);

    return InkWell(
      onTap: () {
        setState(() {
          _selectedGender = gender;
        });
      },
      borderRadius: BorderRadius.circular(16),
      child: Card(
        color: isSelected ? color.withOpacity(0.12) : theme.cardColor,
        elevation: isSelected ? 2 : 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: isSelected ? color : Colors.transparent,
            width: 2,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 24.0),
          child: Column(
            children: [
              Icon(
                icon,
                size: 48,
                color: isSelected ? color : theme.colorScheme.secondary,
              ),
              const SizedBox(height: 8),
              Text(
                gender,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: isSelected ? color : theme.colorScheme.secondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCounterCard({
    required String title,
    required int value,
    required VoidCallback onDecrement,
    required VoidCallback onIncrement,
  }) {
    final theme = Theme.of(context);
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(
              title,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.secondary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '$value',
              style: const TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton.filledTonal(
                  onPressed: onDecrement,
                  icon: const Icon(Icons.remove),
                ),
                const SizedBox(width: 16),
                IconButton.filledTonal(
                  onPressed: onIncrement,
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
