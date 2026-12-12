class DailyGoalModel {
  final String id;
  final String userId;
  final int targetSteps;
  final int targetCalories;
  final int targetWaterMl;
  final int targetWorkoutMinutes;
  final DateTime goalDate;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isSynced;

  const DailyGoalModel({
    required this.id,
    required this.userId,
    required this.targetSteps,
    required this.targetCalories,
    required this.targetWaterMl,
    required this.targetWorkoutMinutes,
    required this.goalDate,
    required this.createdAt,
    required this.updatedAt,
    this.isSynced = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'target_steps': targetSteps,
      'target_calories': targetCalories,
      'target_water_ml': targetWaterMl,
      'target_workout_minutes': targetWorkoutMinutes,
      'goal_date': goalDate.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'is_synced': isSynced ? 1 : 0,
    };
  }
  Map<String, dynamic> toSupabaseMap() {
    return {
      'id': id,
      'user_id': userId,
      'target_steps': targetSteps,
      'target_calories': targetCalories,
      'target_water_ml': targetWaterMl,
      'target_workout_minutes': targetWorkoutMinutes,
      'goal_date': goalDate.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory DailyGoalModel.fromMap(Map<String, dynamic> map) {
    return DailyGoalModel(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      targetSteps: map['target_steps'] as int,
      targetCalories: map['target_calories'] as int,
      targetWaterMl: map['target_water_ml'] as int,
      targetWorkoutMinutes: map['target_workout_minutes'] as int,
      goalDate: DateTime.parse(map['goal_date'] as String),
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
      isSynced: (map['is_synced'] as int) == 1,
    );
  }
}
