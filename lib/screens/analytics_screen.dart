import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/bmi_entry.dart';
import '../providers/theme_provider.dart';
import '../providers/bmi_provider.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({Key? key}) : super(key: key);

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  int _selectedPeriod = 0; // 0 = Weekly (7 days), 1 = Monthly (30 days)

  @override
  Widget build(BuildContext context) {
    final bmiProvider = Provider.of<BmiProvider>(context);
    final themeProvider = Provider.of<ThemeProvider>(context);
    final theme = Theme.of(context);
    final isMetric = themeProvider.isMetric;

    final today = DateUtils.dateOnly(DateTime.now());
    final limitDays = _selectedPeriod == 0 ? 7 : 30;
    final startDate = today.subtract(Duration(days: limitDays - 1));

    // Filter entries for the period
    final periodEntries = bmiProvider.history.where((entry) {
      final dateOnly = DateUtils.dateOnly(entry.date);
      return dateOnly.isAtSameMomentAs(startDate) || dateOnly.isAfter(startDate);
    }).toList();

    // Sort chronologically (oldest to newest)
    periodEntries.sort((a, b) => a.date.compareTo(b.date));

    // Group entries by day
    final Map<DateTime, List<BmiEntry>> grouped = {};
    for (final entry in periodEntries) {
      final dateOnly = DateUtils.dateOnly(entry.date);
      grouped.putIfAbsent(dateOnly, () => []).add(entry);
    }

    // Build the spots lists
    final List<FlSpot> weightSpots = [];
    final List<FlSpot> bmiSpots = [];
    for (int d = 0; d < limitDays; d++) {
      final targetDate = startDate.add(Duration(days: d));
      final entriesForDay = grouped[targetDate];
      if (entriesForDay != null && entriesForDay.isNotEmpty) {
        final avgWeightVal = entriesForDay.map((e) => e.weight).reduce((a, b) => a + b) / entriesForDay.length;
        final avgBmiVal = entriesForDay.map((e) => e.bmi).reduce((a, b) => a + b) / entriesForDay.length;

        weightSpots.add(FlSpot(
          d.toDouble(),
          isMetric ? avgWeightVal : avgWeightVal * 2.20462,
        ));
        bmiSpots.add(FlSpot(
          d.toDouble(),
          avgBmiVal,
        ));
      }
    }

    // Stats
    double avgBmi = 0.0;
    double avgWeight = 0.0;
    double weightDelta = 0.0;

    if (periodEntries.isNotEmpty) {
      avgBmi = periodEntries.map((e) => e.bmi).reduce((a, b) => a + b) / periodEntries.length;
      avgWeight = periodEntries.map((e) => e.weight).reduce((a, b) => a + b) / periodEntries.length;
      weightDelta = periodEntries.last.weight - periodEntries.first.weight;
    }

    final avgWeightText = isMetric
        ? '${avgWeight.toStringAsFixed(1)} kg'
        : '${(avgWeight * 2.20462).toStringAsFixed(1)} lbs';

    final weightDeltaText = isMetric
        ? '${weightDelta >= 0 ? '+' : ''}${weightDelta.toStringAsFixed(1)} kg'
        : '${weightDelta >= 0 ? '+' : ''}${(weightDelta * 2.20462).toStringAsFixed(1)} lbs';

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'ANALYTICS',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Segment Control
              SegmentedButton<int>(
                segments: const [
                  ButtonSegment<int>(
                    value: 0,
                    label: Text('Weekly (7D)'),
                    icon: Icon(Icons.view_week),
                  ),
                  ButtonSegment<int>(
                    value: 1,
                    label: Text('Monthly (30D)'),
                    icon: Icon(Icons.calendar_month),
                  ),
                ],
                selected: {_selectedPeriod},
                onSelectionChanged: (Set<int> newSelection) {
                  setState(() {
                    _selectedPeriod = newSelection.first;
                  });
                },
              ),
              const SizedBox(height: 20),

              if (periodEntries.isEmpty) ...[
                const SizedBox(height: 80),
                Center(
                  child: Column(
                    children: [
                      Icon(
                        Icons.analytics_outlined,
                        size: 72,
                        color: theme.colorScheme.secondary.withOpacity(0.3),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Not enough log entries for this period',
                        style: TextStyle(
                          fontSize: 16,
                          color: theme.colorScheme.secondary.withOpacity(0.6),
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Perform calculations to generate analytics charts.',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ] else ...[
                // Stats Row
                Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        context,
                        title: 'Average BMI',
                        value: avgBmi.toStringAsFixed(1),
                        icon: Icons.speed,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildStatCard(
                        context,
                        title: 'Average Weight',
                        value: avgWeightText,
                        icon: Icons.fitness_center,
                        color: Colors.green,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _buildWeightChangeCard(context, weightDeltaText, weightDelta),
                const SizedBox(height: 20),

                // Charts
                _buildChartCard(
                  context,
                  title: 'Weight Trend',
                  child: _LineChartWidget(
                    spots: weightSpots,
                    startDate: startDate,
                    limitDays: limitDays,
                    isBmi: false,
                    isMetric: isMetric,
                    lineColor: Colors.green,
                  ),
                ),
                const SizedBox(height: 20),

                _buildChartCard(
                  context,
                  title: 'BMI Trend',
                  child: _LineChartWidget(
                    spots: bmiSpots,
                    startDate: startDate,
                    limitDays: limitDays,
                    isBmi: true,
                    isMetric: isMetric,
                    lineColor: theme.colorScheme.primary,
                  ),
                ),
              ],
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(
    BuildContext context, {
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    final theme = Theme.of(context);
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 13,
                    color: theme.colorScheme.secondary.withOpacity(0.8),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Icon(icon, color: color, size: 20),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeightChangeCard(BuildContext context, String deltaText, double delta) {
    final theme = Theme.of(context);
    final isLoss = delta < 0;
    final isNoChange = delta == 0.0;
    final displayColor = isNoChange
        ? Colors.grey
        : isLoss
            ? Colors.green
            : Colors.deepOrangeAccent;

    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Net Weight Change in period',
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
            Row(
              children: [
                Icon(
                  isNoChange
                      ? Icons.remove
                      : isLoss
                          ? Icons.trending_down
                          : Icons.trending_up,
                  color: displayColor,
                  size: 20,
                ),
                const SizedBox(width: 6),
                Text(
                  deltaText,
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 18,
                    color: displayColor,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChartCard(BuildContext context, {required String title, required Widget child}) {
    final theme = Theme.of(context);
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 220,
              child: child,
            ),
          ],
        ),
      ),
    );
  }
}

class _LineChartWidget extends StatelessWidget {
  final List<FlSpot> spots;
  final DateTime startDate;
  final int limitDays;
  final bool isBmi;
  final bool isMetric;
  final Color lineColor;

  const _LineChartWidget({
    Key? key,
    required this.spots,
    required this.startDate,
    required this.limitDays,
    required this.isBmi,
    required this.isMetric,
    required this.lineColor,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (spots.isEmpty) return const SizedBox();

    double minY = double.infinity;
    double maxY = double.negativeInfinity;

    for (final spot in spots) {
      final val = spot.y;
      if (val < minY) minY = val;
      if (val > maxY) maxY = val;
    }

    // Give some padding to Y-axis min/max
    final range = maxY - minY;
    minY = (minY - (range > 0 ? range * 0.15 : 2.0)).clamp(0, double.infinity);
    maxY = maxY + (range > 0 ? range * 0.15 : 2.0);

    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: range > 0 ? range / 4 : 5,
          getDrawingHorizontalLine: (value) {
            return FlLine(
              color: Colors.grey.withOpacity(0.12),
              strokeWidth: 1.5,
            );
          },
        ),
        titlesData: FlTitlesData(
          show: true,
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30,
              interval: 1,
              getTitlesWidget: (value, meta) {
                int dayOffset = value.toInt();
                if (dayOffset < 0 || dayOffset >= limitDays) return const SizedBox();

                // Group bottom titles intervals to avoid overlapping labels on monthly period
                if (limitDays == 30 && dayOffset % 5 != 0 && dayOffset != limitDays - 1) {
                  return const SizedBox();
                }

                final date = startDate.add(Duration(days: dayOffset));
                return Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Text(
                    '${date.day}/${date.month}',
                    style: const TextStyle(fontSize: 10, color: Colors.grey),
                  ),
                );
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              interval: range > 0 ? range / 4 : 5,
              getTitlesWidget: (value, meta) {
                return Text(
                  value.toStringAsFixed(1),
                  style: const TextStyle(fontSize: 10, color: Colors.grey),
                );
              },
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        minX: 0,
        maxX: (limitDays - 1).toDouble(),
        minY: minY,
        maxY: maxY,
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: spots.length > 1, // Avoid crash or weird rendering when only 1 spot is present
            color: lineColor,
            barWidth: 4,
            isStrokeCapRound: true,
            dotData: const FlDotData(show: true),
            belowBarData: BarAreaData(
              show: true,
              color: lineColor.withOpacity(0.12),
            ),
          ),
        ],
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            tooltipBgColor: Colors.blueGrey.withOpacity(0.8),
            getTooltipItems: (touchedSpots) {
              return touchedSpots.map((spot) {
                final dayOffset = spot.x.toInt();
                final date = startDate.add(Duration(days: dayOffset));
                final label = isBmi
                    ? '${spot.y.toStringAsFixed(1)} BMI'
                    : isMetric
                        ? '${spot.y.toStringAsFixed(1)} kg'
                        : '${spot.y.toStringAsFixed(1)} lbs';
                return LineTooltipItem(
                  '$label\n${date.day}/${date.month}',
                  const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                );
              }).toList();
            },
          ),
        ),
      ),
    );
  }
}
