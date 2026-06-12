class UserGoal {
  final double targetWeight; // in kg
  final double targetBmi;

  UserGoal({
    required this.targetWeight,
    required this.targetBmi,
  });

  Map<String, dynamic> toMap() {
    return {
      'targetWeight': targetWeight,
      'targetBmi': targetBmi,
    };
  }

  factory UserGoal.fromMap(Map<String, dynamic> map) {
    return UserGoal(
      targetWeight: (map['targetWeight'] as num).toDouble(),
      targetBmi: (map['targetBmi'] as num).toDouble(),
    );
  }
}
