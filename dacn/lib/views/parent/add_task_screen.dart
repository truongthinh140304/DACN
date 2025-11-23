import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/child_viewmodel.dart';
import '../../viewmodels/task_viewmodel.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/storage_service.dart';
import '../../widgets/custom_card.dart';
import '../../widgets/custom_button.dart';

class AddTaskScreen extends StatefulWidget {
  const AddTaskScreen({super.key});

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final StorageService _storageService = StorageService();
  int? _selectedChildId;
  double _reward = 0;

  @override
  void initState() {
    super.initState();
    _loadChildren();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _loadChildren() async {
    final userData = await _storageService.getUserData();
    if (userData != null) {
      final childViewModel = Provider.of<ChildViewModel>(context, listen: false);
      await childViewModel.loadChildren(userData['id'] as int);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedChildId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Vui lòng chọn trẻ'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
      return;
    }

    final taskViewModel = Provider.of<TaskViewModel>(context, listen: false);
    final success = await taskViewModel.createTask(
      childId: _selectedChildId!,
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim().isEmpty
          ? null
          : _descriptionController.text.trim(),
      reward: _reward.toInt(),
    );

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Thêm nhiệm vụ thành công'),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
      Navigator.of(context).pop();
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(taskViewModel.errorMessage ?? 'Thêm nhiệm vụ thất bại'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('Thêm nhiệm vụ'),
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: Colors.white,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header Icon
              CustomCard(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        gradient: AppColors.secondaryGradient,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.task_alt,
                        color: AppColors.textWhite,
                        size: 40,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Tạo nhiệm vụ mới',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              // Child selection
              Consumer<ChildViewModel>(
                builder: (context, childViewModel, _) {
                  return DropdownButtonFormField<int>(
                    value: _selectedChildId,
                    decoration: const InputDecoration(
                      labelText: 'Chọn trẻ',
                      prefixIcon: Icon(Icons.child_care),
                    ),
                    items: childViewModel.children.map((child) {
                      return DropdownMenuItem(
                        value: child.id,
                        child: Text(child.name),
                      );
                    }).toList(),
                    onChanged: (value) => setState(() => _selectedChildId = value),
                    validator: (value) {
                      if (value == null) {
                        return 'Vui lòng chọn trẻ';
                      }
                      return null;
                    },
                  );
                },
              ),
              const SizedBox(height: 24),
              // Title
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Tiêu đề nhiệm vụ',
                  prefixIcon: Icon(Icons.title),
                  hintText: 'Ví dụ: Dọn dẹp phòng',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Vui lòng nhập tiêu đề';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              // Description
              TextFormField(
                controller: _descriptionController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Mô tả (tùy chọn)',
                  prefixIcon: Icon(Icons.description),
                  hintText: 'Mô tả chi tiết về nhiệm vụ...',
                ),
              ),
              const SizedBox(height: 24),
              // Reward Slider
              CustomCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: AppColors.accentYellow.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.star,
                            color: AppColors.accentYellow,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Điểm thưởng',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textLight,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${_reward.toInt()} điểm',
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.accentYellow,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Slider(
                      value: _reward,
                      min: 0,
                      max: 100,
                      divisions: 20,
                      activeColor: AppColors.accentYellow,
                      inactiveColor: AppColors.textLight.withOpacity(0.3),
                      label: '${_reward.toInt()} điểm',
                      onChanged: (value) {
                        setState(() {
                          _reward = value;
                        });
                      },
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '0',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textLight,
                          ),
                        ),
                        Text(
                          '100',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textLight,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Trẻ sẽ nhận số điểm này khi hoàn thành nhiệm vụ',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textLight,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              // Submit button
              CustomButton(
                text: 'Tạo nhiệm vụ',
                onPressed: _submit,
                icon: Icons.check,
                useGradient: true,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
