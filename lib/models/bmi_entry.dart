class BmiEntry {
  final int? id;
  final DateTime date;
  final double weight; // in kg
  final double height; // in cm
  final double bmi;
  final String category;
  final int age;
  final String gender;

  BmiEntry({
    this.id,
    required this.date,
    required this.weight,
    required this.height,
    required this.bmi,
    required this.category,
    required this.age,
    required this.gender,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'weight': weight,
      'height': height,
      'bmi': bmi,
      'category': category,
      'age': age,
      'gender': gender,
    };
  }

  factory BmiEntry.fromMap(Map<String, dynamic> map) {
    return BmiEntry(
      id: map['id'] as int?,
      date: DateTime.parse(map['date'] as String),
      weight: (map['weight'] as num).toDouble(),
      height: (map['height'] as num).toDouble(),
      bmi: (map['bmi'] as num).toDouble(),
      category: map['category'] as String,
      age: map['age'] as int,
      gender: map['gender'] as String,
    );
  }

  BmiEntry copyWith({
    int? id,
    DateTime? date,
    double? weight,
    double? height,
    double? bmi,
    String? category,
    int? age,
    String? gender,
  }) {
    return BmiEntry(
      id: id ?? this.id,
      date: date ?? this.date,
      weight: weight ?? this.weight,
      height: height ?? this.height,
      bmi: bmi ?? this.bmi,
      category: category ?? this.category,
      age: age ?? this.age,
      gender: gender ?? this.gender,
    );
  }
}
