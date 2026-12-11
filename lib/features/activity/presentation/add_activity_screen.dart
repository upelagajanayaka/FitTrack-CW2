import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/constants/app_colors.dart';
import '../../../data/models/activity_model.dart';
import '../../../providers/activity_controller.dart';
import '../../../providers/auth_provider.dart';

class AddActivityScreen extends ConsumerStatefulWidget {
  final ActivityModel? activity;

  const AddActivityScreen({
    super.key,
    this.activity,
  });

  @override
  ConsumerState<AddActivityScreen> createState() =>
      _AddActivityScreenState();
}

class _AddActivityScreenState extends ConsumerState<AddActivityScreen> {
  final _formKey = GlobalKey<FormState>();
  final _valueController = TextEditingController();
  final _notesController = TextEditingController();

  String _activityType = 'steps';
  DateTime _activityDate = DateTime.now();
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();

    final activity = widget.activity;

    if (activity != null) {
      _activityType = activity.activityType;
      _valueController.text = activity.value.toString();
      _notesController.text = activity.notes ?? '';
      _activityDate = activity.activityDate;
    }
  }

  @override
  void dispose() {
    _valueController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  String get _unit {
    switch (_activityType) {
      case 'steps':
        return 'steps';
      case 'calories':
        return 'kcal';
      case 'water':
        return 'ml';
      default:
        return 'minutes';
    }
  }

  Future<void> _saveActivity() async {
    if (!_formKey.currentState!.validate()) return;

    final user = ref.read(currentUserProvider);
    if (user == null) return;

    setState(() => _isSaving = true);

    final now = DateTime.now();

    final existingActivity = widget.activity;

    final activity = ActivityModel(
      id: existingActivity?.id ?? const Uuid().v4(),
      userId: user.id,
      activityType: _activityType,
      value: int.parse(_valueController.text.trim()),
      unit: _unit,
      activityDate: _activityDate,
      notes: _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim(),
      createdAt: existingActivity?.createdAt ?? now,
      updatedAt: now,
    );
    try {
      if (existingActivity == null) {
        await ref
            .read(activityControllerProvider)
            .addActivity(activity);
      } else {
        await ref
            .read(activityControllerProvider)
            .updateActivity(activity);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Activity saved successfully.'),
          backgroundColor: AppColors.success,
        ),
      );

      Navigator.pop(context);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to save activity: $error'),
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
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(widget.activity == null ? 'Add Activity' : 'Edit Activity'),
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
                widget.activity == null
                    ? 'Record your activity'
                    : 'Update your activity',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Keep track of your daily fitness progress.',
                style: TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 24),

              DropdownButtonFormField<String>(
                initialValue: _activityType,
                decoration: InputDecoration(
                  labelText: 'Activity type',
                  prefixIcon: Icon(
                    switch (_activityType) {
                      'steps' => Icons.directions_walk,
                      'calories' => Icons.local_fire_department,
                      'water' => Icons.water_drop,
                      'workout' => Icons.fitness_center,
                      _ => Icons.fitness_center,
                    },
                  ),
                  border: const OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'steps',
                    child: Text('Steps'),
                  ),
                  DropdownMenuItem(
                    value: 'calories',
                    child: Text('Calories burned'),
                  ),
                  DropdownMenuItem(
                    value: 'water',
                    child: Text('Water intake'),
                  ),
                  DropdownMenuItem(
                    value: 'workout',
                    child: Text('Workout'),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _activityType = value);
                  }
                },
              ),
              const SizedBox(height: 20),

              TextFormField(
                controller: _valueController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Value',
                  hintText: 'Enter $_unit',
                  prefixIcon: const Icon(Icons.edit),
                  border: const OutlineInputBorder(),
                ),
                validator: (value) {
                  final number = int.tryParse(value?.trim() ?? '');

                  if (number == null || number <= 0) {
                    return 'Enter a number greater than zero.';
                  }

                  return null;
                },
              ),
              const SizedBox(height: 20),

              InkWell(
                onTap: () async {
                  final selectedDate = await showDatePicker(
                    context: context,
                    initialDate: _activityDate,
                    firstDate: DateTime(2020),
                    lastDate: DateTime.now(),
                  );

                  if (selectedDate != null) {
                    setState(() => _activityDate = selectedDate);
                  }
                },
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Activity date',
                    prefixIcon: Icon(Icons.calendar_today),
                    border: OutlineInputBorder(),
                  ),
                  child: Text(
                    '${_activityDate.day.toString().padLeft(2, '0')}/'
                        '${_activityDate.month.toString().padLeft(2, '0')}/'
                        '${_activityDate.year}',
                  ),
                ),
              ),
              const SizedBox(height: 20),

              TextFormField(
                controller: _notesController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Notes (optional)',
                  hintText: 'Add some details about your activity',
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _saveActivity,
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
                    widget.activity == null ? 'Save Activity' : 'Update Activity',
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
