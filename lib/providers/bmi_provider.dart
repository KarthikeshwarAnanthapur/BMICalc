import 'package:flutter/foundation.dart';
import '../models/bmi_entry.dart';
import '../models/user_goal.dart';
import '../database/database_helper.dart';

class BmiProvider with ChangeNotifier {
  List<BmiEntry> _history = [];
  UserGoal? _goal;

  // Temporary calculations
  double? _lastCalculatedBmi;
  String? _lastCategory;

  List<BmiEntry> get history => _history;
  UserGoal? get goal => _goal;
  double? get lastCalculatedBmi => _lastCalculatedBmi;
  String? get lastCategory => _lastCategory;

  BmiProvider() {
    loadHistory();
    loadGoal();
  }

  Future<void> loadHistory() async {
    _history = await DatabaseHelper.instance.getBmiEntries();
    notifyListeners();
  }

  Future<void> loadGoal() async {
    _goal = await DatabaseHelper.instance.getGoal();
    notifyListeners();
  }

  // Calculate BMI and Category
  double calculateBmi(double weightKg, double heightCm) {
    if (weightKg <= 0 || heightCm <= 0) return 0.0;
    double heightM = heightCm / 100.0;
    double bmi = weightKg / (heightM * heightM);
    return double.parse(bmi.toStringAsFixed(1));
  }

  String getBmiCategory(double bmi) {
    if (bmi < 18.5) return 'Underweight';
    if (bmi >= 18.5 && bmi < 25) return 'Normal';
    if (bmi >= 25 && bmi < 30) return 'Overweight';
    return 'Obese';
  }

  String getAdviceForCategory(String category) {
    switch (category) {
      case 'Underweight':
        return 'Increase healthy calorie intake. Focus on nutrient-dense foods like nuts, seeds, and lean proteins.';
      case 'Normal':
        return 'Maintain healthy lifestyle. Continue your balanced nutrition and consistent exercise habits.';
      case 'Overweight':
        return 'Increase activity levels. Improve nutrition habits by incorporating more whole foods and physical exercise.';
      case 'Obese':
        return 'Structured weight management guidance. We recommend starting with a light daily walk and consulting with a healthcare professional.';
      default:
        return 'Maintain a healthy lifestyle!';
    }
  }

  Future<BmiEntry> addBmiEntry({
    required double weight,
    required double height,
    required int age,
    required String gender,
    DateTime? date,
  }) async {
    final computedBmi = calculateBmi(weight, height);
    final category = getBmiCategory(computedBmi);
    final entry = BmiEntry(
      date: date ?? DateTime.now(),
      weight: weight,
      height: height,
      bmi: computedBmi,
      category: category,
      age: age,
      gender: gender,
    );

    int id = await DatabaseHelper.instance.insertBmiEntry(entry);
    final savedEntry = entry.copyWith(id: id);
    _lastCalculatedBmi = computedBmi;
    _lastCategory = category;

    await loadHistory();
    return savedEntry;
  }

  Future<void> updateBmiEntry(BmiEntry entry) async {
    final computedBmi = calculateBmi(entry.weight, entry.height);
    final category = getBmiCategory(computedBmi);
    final updatedEntry = entry.copyWith(bmi: computedBmi, category: category);

    await DatabaseHelper.instance.updateBmiEntry(updatedEntry);
    await loadHistory();
  }

  Future<void> deleteBmiEntry(int id) async {
    await DatabaseHelper.instance.deleteBmiEntry(id);
    await loadHistory();
  }

  Future<void> setGoal({required double targetWeight, required double targetBmi}) async {
    final newGoal = UserGoal(targetWeight: targetWeight, targetBmi: targetBmi);
    await DatabaseHelper.instance.saveGoal(newGoal);
    _goal = newGoal;
    notifyListeners();
  }

  Future<void> resetAll() async {
    await DatabaseHelper.instance.resetAllData();
    _history = [];
    _goal = null;
    _lastCalculatedBmi = null;
    _lastCategory = null;
    notifyListeners();
  }

  Future<void> clearAllHistory() async {
    await DatabaseHelper.instance.clearHistory();
    _history = [];
    _lastCalculatedBmi = null;
    _lastCategory = null;
    notifyListeners();
  }
}
