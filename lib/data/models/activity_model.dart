class ActivityModel {
  final String id;
  final String userId;
  final String activityType;
  final int value;
  final String unit;
  final DateTime activityDate;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isSynced;

  const ActivityModel({
    required this.id,
    required this.userId,
    required this.activityType,
    required this.value,
    required this.unit,
    required this.activityDate,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
    this.isSynced = false,
  });

  Map<String, dynamic> toMap() {

    return {
      'id': id,
      'user_id': userId,
      'activity_type': activityType,
      'value': value,
      'unit': unit,
      'activity_date': activityDate.toIso8601String(),
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'is_synced': isSynced ? 1 : 0,
    };
  }
  Map<String, dynamic> toSupabaseMap() {
    return {
      'id': id,
      'user_id': userId,
      'activity_type': activityType,
      'value': value,
      'unit': unit,
      'activity_date': activityDate.toIso8601String(),
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory ActivityModel.fromMap(Map<String, dynamic> map) {
    return ActivityModel(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      activityType: map['activity_type'] as String,
      value: map['value'] as int,
      unit: map['unit'] as String,
      activityDate: DateTime.parse(map['activity_date'] as String),
      notes: map['notes'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
      isSynced: (map['is_synced'] as int) == 1,
    );
  }
  ActivityModel copyWith({
    String? id,
    String? userId,
    String? activityType,
    int? value,
    String? unit,
    DateTime? activityDate,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isSynced,
  }) {
    return ActivityModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      activityType: activityType ?? this.activityType,
      value: value ?? this.value,
      unit: unit ?? this.unit,
      activityDate: activityDate ?? this.activityDate,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isSynced: isSynced ?? this.isSynced,
    );
  }
}
