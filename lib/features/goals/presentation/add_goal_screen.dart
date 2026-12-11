import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/constants/app_colors.dart';
import '../../../data/models/daily_goal_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/daily_goal_controller.dart';
import '../../../providers/daily_goal_provider.dart';

class AddGoalScreen extends ConsumerStatefulWidget {
  final DailyGoalModel? goal;

  const AddGoalScreen({super.key, this.goal});

  @override
  ConsumerState<AddGoalScreen> createState() => _AddGoalScreenState();
}

class _AddGoalScreenState extends ConsumerState<AddGoalScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _stepsController;
  late final TextEditingController _caloriesController;
  late final TextEditingController _waterController;
  late final TextEditingController _workoutController;

  bool _isSaving = false;

  @override
  void initState() {
    super.initState();

    final goal = widget.goal;

    _stepsController = TextEditingController(
      text: goal?.targetSteps.toString() ?? '10000',
    );
    _caloriesController = TextEditingController(
      text: goal?.targetCalories.toString() ?? '500',
    );
    _waterController = TextEditingController(
      text: goal?.targetWaterMl.toString() ?? '2000',
    );
    _workoutController = TextEditingController(
      text: goal?.targetWorkoutMinutes.toString() ?? '60',
    );
  }

  @override
  void dispose() {
    _stepsController.dispose();
    _caloriesController.dispose();
    _waterController.dispose();
    _workoutController.dispose();
    super.dispose();
  }

  Widget _buildGoalField({
    required String label,
    required String hint,
    required TextEditingController controller,
    required IconData icon,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: TextFormField(
        controller: controller,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          prefixIcon: Icon(icon, color: AppColors.primary),
          filled: true,
          fillColor: AppColors.surface,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        validator: (value) {
          final number = int.tryParse(value ?? '');

          if (number == null || number <= 0) {
            return 'Enter a number greater than zero';
          }

          return null;
        },
      ),
    );
  }

  Future<void> _saveGoal() async {
    if (!_formKey.currentState!.validate()) return;

    final user = ref.read(currentUserProvider);

    if (user == null) return;

    setState(() => _isSaving = true);

    try {
      final now = DateTime.now();

      final repository = ref.read(dailyGoalRepositoryProvider);
      final existingGoals = await repository.getGoals(user.id);

      final todayGoal = existingGoals.where((goal) {
        return goal.goalDate.year == now.year &&
            goal.goalDate.month == now.month &&
            goal.goalDate.day == now.day;
      }).firstOrNull;

      final existingGoal = widget.goal ?? todayGoal;

      final goal = DailyGoalModel(
        id: existingGoal?.id ?? const Uuid().v4(),
        userId: user.id,
        targetSteps: int.parse(_stepsController.text),
        targetCalories: int.parse(_caloriesController.text),
        targetWaterMl: int.parse(_waterController.text),
        targetWorkoutMinutes: int.parse(_workoutController.text),
        goalDate: existingGoal?.goalDate ?? DateTime(now.year, now.month, now.day),
        createdAt: existingGoal?.createdAt ?? now,
        updatedAt: now,
      );

      final controller = ref.read(dailyGoalControllerProvider);

      if (existingGoal == null) {
        await controller.addGoal(goal);
      } else {
        await controller.updateGoal(goal);
      }

      ref.invalidate(dailyGoalsProvider(user.id));

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            existingGoal == null
                ? 'Daily goals saved successfully'
                : 'Daily goals updated successfully',
          ),
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to save goals: $e')),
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
        title: Text(widget.goal == null ? 'Set Daily Goals' : 'Edit Daily Goals'),
        backgroundColor: AppColors.background,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const AddGoalScreen(),
            ),
          );
        },
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.edit_rounded),
        label: const Text('Set / Edit Goals'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'Set your daily targets',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Choose realistic targets to help you stay consistent.',
              style: TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 24),
            _buildGoalField(
              label: 'Daily Steps',
              hint: 'Example: 10000',
              controller: _stepsController,
              icon: Icons.directions_walk_rounded,
            ),
            _buildGoalField(
              label: 'Calories Burned (kcal)',
              hint: 'Example: 500',
              controller: _caloriesController,
              icon: Icons.local_fire_department_rounded,
            ),
            _buildGoalField(
              label: 'Water Intake (ml)',
              hint: 'Example: 2000',
              controller: _waterController,
              icon: Icons.water_drop_rounded,
            ),
            _buildGoalField(
              label: 'Workout Duration (minutes)',
              hint: 'Example: 60',
              controller: _workoutController,
              icon: Icons.fitness_center_rounded,
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 52,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _saveGoal,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: _isSaving
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(
                  widget.goal == null ? 'Save Goals' : 'Update Goals',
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
    );
  }
}
