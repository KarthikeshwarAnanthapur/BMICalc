import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/bmi_entry.dart';
import '../providers/theme_provider.dart';
import '../providers/bmi_provider.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({Key? key}) : super(key: key);

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bmiProvider = Provider.of<BmiProvider>(context);
    final themeProvider = Provider.of<ThemeProvider>(context);
    final theme = Theme.of(context);
    final isMetric = themeProvider.isMetric;

    // Filtered logs
    final filteredHistory = bmiProvider.history.where((entry) {
      final query = _searchQuery.toLowerCase();
      final dateString = _formatDate(entry.date).toLowerCase();
      final weightString = isMetric
          ? '${entry.weight} kg'
          : '${(entry.weight * 2.20462).toStringAsFixed(1)} lbs';
      final heightString = isMetric
          ? '${entry.height} cm'
          : '${(entry.height / 2.54).toStringAsFixed(1)} in';

      return entry.category.toLowerCase().contains(query) ||
          entry.bmi.toString().contains(query) ||
          dateString.contains(query) ||
          weightString.toLowerCase().contains(query) ||
          heightString.toLowerCase().contains(query) ||
          entry.gender.toLowerCase().contains(query);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'LOG HISTORY',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          if (bmiProvider.history.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep_outlined),
              tooltip: 'Clear All History',
              onPressed: () => _showClearAllDialog(context, bmiProvider),
            ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search by date, category, values...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          setState(() {
                            _searchController.clear();
                            _searchQuery = '';
                          });
                        },
                      )
                    : null,
                filled: true,
                fillColor: theme.cardColor,
                contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
            ),
          ),

          // Log List
          Expanded(
            child: filteredHistory.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.history_toggle_off,
                          size: 64,
                          color: theme.colorScheme.secondary.withOpacity(0.4),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _searchQuery.isNotEmpty
                              ? 'No matching entries found'
                              : 'No BMI logs yet',
                          style: TextStyle(
                            fontSize: 16,
                            color: theme.colorScheme.secondary.withOpacity(0.6),
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    itemCount: filteredHistory.length,
                    itemBuilder: (context, index) {
                      final entry = filteredHistory[index];
                      return _buildHistoryCard(context, entry, bmiProvider, themeProvider);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryCard(
    BuildContext context,
    BmiEntry entry,
    BmiProvider bmiProvider,
    ThemeProvider themeProvider,
  ) {
    final theme = Theme.of(context);
    final isMetric = themeProvider.isMetric;

    // Metric conversions
    final heightText = isMetric
        ? '${entry.height.toStringAsFixed(1)} cm'
        : '${(entry.height / 2.54).toStringAsFixed(1)} in';
    final weightText = isMetric
        ? '${entry.weight.toStringAsFixed(1)} kg'
        : '${(entry.weight * 2.20462).toStringAsFixed(1)} lbs';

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

    return Dismissible(
      key: Key(entry.id.toString()),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: Colors.redAccent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      direction: DismissDirection.endToStart,
      onDismissed: (direction) async {
        final entryId = entry.id;
        if (entryId != null) {
          await bmiProvider.deleteBmiEntry(entryId);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text('Log deleted'),
                action: SnackBarAction(
                  label: 'UNDO',
                  onPressed: () async {
                    await bmiProvider.addBmiEntry(
                      weight: entry.weight,
                      height: entry.height,
                      age: entry.age,
                      gender: entry.gender,
                      date: entry.date,
                    );
                  },
                ),
              ),
            );
          }
        }
      },
      child: Card(
        elevation: 1,
        margin: const EdgeInsets.symmetric(vertical: 6),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              // BMI circle score
              Container(
                height: 50,
                width: 50,
                decoration: BoxDecoration(
                  color: categoryColor.withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  entry.bmi.toStringAsFixed(1),
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                    color: categoryColor,
                  ),
                ),
              ),
              const SizedBox(width: 16),

              // Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          entry.category,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: categoryColor,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '•  ${entry.gender}',
                          style: TextStyle(
                            fontSize: 12,
                            color: theme.colorScheme.secondary.withOpacity(0.6),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Weight: $weightText  |  Height: $heightText',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _formatDate(entry.date),
                      style: TextStyle(
                        fontSize: 10,
                        color: theme.colorScheme.secondary.withOpacity(0.5),
                      ),
                    ),
                  ],
                ),
              ),

              // Actions
              IconButton(
                icon: const Icon(Icons.edit_outlined, size: 20),
                onPressed: () => _showEditDialog(context, entry, bmiProvider, themeProvider),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showClearAllDialog(BuildContext context, BmiProvider bmiProvider) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Clear All History'),
          content: const Text(
            'Are you sure you want to delete all BMI logs? This action cannot be undone and will reset your history.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('CANCEL'),
            ),
            TextButton(
              onPressed: () async {
                await bmiProvider.clearAllHistory();
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('All history logs cleared'),
                    ),
                  );
                }
              },
              child: const Text(
                'CLEAR ALL',
                style: TextStyle(color: Colors.redAccent),
              ),
            ),
          ],
        );
      },
    );
  }

  String _formatDate(DateTime date) {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year} at ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  void _showEditDialog(
    BuildContext context,
    BmiEntry entry,
    BmiProvider bmiProvider,
    ThemeProvider themeProvider,
  ) {
    final isMetric = themeProvider.isMetric;

    // Convert values for the edit form
    double weightVal = isMetric ? entry.weight : entry.weight * 2.20462;
    double heightVal = isMetric ? entry.height : entry.height / 2.54;

    final weightController = TextEditingController(text: weightVal.toStringAsFixed(1));
    final heightController = TextEditingController(text: heightVal.toStringAsFixed(1));
    final ageController = TextEditingController(text: entry.age.toString());
    String editGender = entry.gender;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Edit Log Entry'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: weightController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: 'Weight (${isMetric ? 'kg' : 'lbs'})',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: heightController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: 'Height (${isMetric ? 'cm' : 'in'})',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: ageController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Age'),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: editGender,
                  decoration: const InputDecoration(labelText: 'Gender'),
                  items: const [
                    DropdownMenuItem(value: 'Male', child: Text('Male')),
                    DropdownMenuItem(value: 'Female', child: Text('Female')),
                  ],
                  onChanged: (val) {
                    if (val != null) {
                      editGender = val;
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('CANCEL'),
            ),
            TextButton(
              onPressed: () async {
                final wInput = double.tryParse(weightController.text);
                final hInput = double.tryParse(heightController.text);
                final aInput = int.tryParse(ageController.text);

                if (wInput == null || hInput == null || aInput == null || wInput <= 0 || hInput <= 0 || aInput <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Please enter valid numeric values'),
                      backgroundColor: Colors.redAccent,
                    ),
                  );
                  return;
                }

                // Convert back to metric if imperial is used
                final weightMetric = isMetric ? wInput : wInput / 2.20462;
                final heightMetric = isMetric ? hInput : hInput * 2.54;

                final updated = entry.copyWith(
                  weight: double.parse(weightMetric.toStringAsFixed(1)),
                  height: double.parse(heightMetric.toStringAsFixed(1)),
                  age: aInput,
                  gender: editGender,
                );

                await bmiProvider.updateBmiEntry(updated);
                if (context.mounted) {
                  Navigator.pop(context);
                }
              },
              child: const Text('SAVE'),
            ),
          ],
        );
      },
    );
  }
}
