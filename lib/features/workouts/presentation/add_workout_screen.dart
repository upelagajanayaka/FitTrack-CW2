import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/constants/app_colors.dart';
import '../../../data/models/workout_model.dart';
import '../../../providers/workout_controller.dart';
import '../../../providers/auth_provider.dart';

class AddWorkoutScreen extends ConsumerStatefulWidget {
  final WorkoutModel? workout;

  const AddWorkoutScreen({
    super.key,
    this.workout,
  });

  @override
  ConsumerState<AddWorkoutScreen> createState() =>
      _AddWorkoutScreenState();
}

class _AddWorkoutScreenState extends ConsumerState<AddWorkoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _durationController = TextEditingController();
  final _caloriesController = TextEditingController();
  final _notesController = TextEditingController();

  String _category = 'Cardio';
  DateTime _workoutDate = DateTime.now();
  bool _isSaving = false;

  final List<String> _categories = [
    'Cardio',
    'Strength',
    'Cycling',
    'Flexibility',
    'Running',
    'Other',
  ];

  @override
  void initState() {
    super.initState();

    final workout = widget.workout;

    if (workout != null) {
      _titleController.text = workout.title;
      _durationController.text = workout.durationMinutes.toString();
      _caloriesController.text = workout.caloriesBurned.toString();
      _notesController.text = workout.notes ?? '';
      _category = workout.category;
      _workoutDate = workout.workoutDate;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _durationController.dispose();
    _caloriesController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _saveWorkout() async {
    if (!_formKey.currentState!.validate()) return;

    final user = ref.read(currentUserProvider);
    if (user == null) return;

    setState(() => _isSaving = true);

    final now = DateTime.now();
    final existingWorkout = widget.workout;

    final workout = WorkoutModel(
      id: existingWorkout?.id ?? const Uuid().v4(),
      userId: user.id,
      title: _titleController.text.trim(),
      category: _category,
      durationMinutes: int.parse(_durationController.text.trim()),
      caloriesBurned: int.parse(_caloriesController.text.trim()),
      workoutDate: _workoutDate,
      notes: _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim(),
      createdAt: existingWorkout?.createdAt ?? now,
      updatedAt: now,
      isSynced: false,
    );

    try {
      if (existingWorkout == null) {
        await ref
            .read(workoutControllerProvider)
            .addWorkout(workout);
      } else {
        await ref
            .read(workoutControllerProvider)
            .updateWorkout(workout);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            existingWorkout == null
                ? 'Workout added successfully.'
                : 'Workout updated successfully.',
          ),
          backgroundColor: AppColors.success,
        ),
      );

      Navigator.pop(context);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to save workout: $error'),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.workout != null;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Workout' : 'Add Workout'),
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isEditing ? 'Update your workout' : 'Record your workout',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Track your training and monitor your fitness progress.',
                style: TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 24),

              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Workout name',
                  hintText: 'e.g. Morning running',
                  prefixIcon: Icon(Icons.fitness_center),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter a workout name.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),

              DropdownButtonFormField<String>(
                initialValue: _category,
                decoration: const InputDecoration(
                  labelText: 'Workout category',
                  prefixIcon: Icon(Icons.category_outlined),
                  border: OutlineInputBorder(),
                ),
                items: _categories.map((category) {
                  return DropdownMenuItem(
                    value: category,
                    child: Row(
                      children: [
                        Icon(
                          switch (category.toLowerCase()) {
                            'cardio' => Icons.directions_run,
                            'strength' => Icons.fitness_center,
                            'cycling' => Icons.directions_bike,
                            'flexibility' => Icons.self_improvement,
                            'running' => Icons.directions_run,
                            _ => Icons.sports_gymnastics,
                          },
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 12),
                        Text(category),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _category = value);
                  }
                },
              ),
              const SizedBox(height: 20),

              TextFormField(
                controller: _durationController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Duration (minutes)',
                  prefixIcon: Icon(Icons.timer_outlined),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  final number = int.tryParse(value?.trim() ?? '');
                  if (number == null || number <= 0) {
                    return 'Enter a duration greater than zero.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),

              TextFormField(
                controller: _caloriesController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Calories burned',
                  prefixIcon: Icon(Icons.local_fire_department_outlined),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  final number = int.tryParse(value?.trim() ?? '');
                  if (number == null || number < 0) {
                    return 'Enter a valid calorie value.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),

              InkWell(
                onTap: () async {
                  final selectedDate = await showDatePicker(
                    context: context,
                    initialDate: _workoutDate,
                    firstDate: DateTime(2020),
                    lastDate: DateTime.now(),
                  );

                  if (selectedDate != null) {
                    setState(() => _workoutDate = selectedDate);
                  }
                },
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Workout date',
                    prefixIcon: Icon(Icons.calendar_today),
                    border: OutlineInputBorder(),
                  ),
                  child: Text(
                    '${_workoutDate.day.toString().padLeft(2, '0')}/'
                        '${_workoutDate.month.toString().padLeft(2, '0')}/'
                        '${_workoutDate.year}',
                  ),
                ),
              ),
              const SizedBox(height: 20),

              TextFormField(
                controller: _notesController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Notes (optional)',
                  hintText: 'Add details about your workout',
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _saveWorkout,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isSaving
                      ? const CircularProgressIndicator(
                    color: Colors.white,
                  )
                      : Text(
                    isEditing ? 'Update Workout' : 'Save Workout',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
