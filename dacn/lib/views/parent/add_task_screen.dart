import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/child_viewmodel.dart';
import '../../viewmodels/task_viewmodel.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/storage_service.dart';

class AddTaskScreen extends StatefulWidget {
  const AddTaskScreen({super.key});

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _rewardController = TextEditingController(text: '0');
  final StorageService _storageService = StorageService();
  int? _selectedChildId;

  @override
  void initState() {
    super.initState();
    _loadChildren();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _rewardController.dispose();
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
        const SnackBar(
          content: Text('Vui lòng chọn trẻ'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final reward = int.tryParse(_rewardController.text) ?? 0;

    final taskViewModel = Provider.of<TaskViewModel>(context, listen: false);
    final success = await taskViewModel.createTask(
      childId: _selectedChildId!,
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim().isEmpty
          ? null
          : _descriptionController.text.trim(),
      reward: reward,
    );

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Thêm nhiệm vụ thành công'),
          backgroundColor: AppColors.success,
        ),
      );
      Navigator.of(context).pop();
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(taskViewModel.errorMessage ?? 'Thêm nhiệm vụ thất bại'),
          backgroundColor: AppColors.error,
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
              // Child selection
              Consumer<ChildViewModel>(
                builder: (context, childViewModel, _) {
                  return DropdownButtonFormField<int>(
                    value: _selectedChildId,
                    decoration: const InputDecoration(
                      labelText: 'Chọn trẻ',
                      prefixIcon: Icon(Icons.child_care),
                      border: OutlineInputBorder(),
                      filled: true,
                      fillColor: AppColors.backgroundWhite,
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
              const SizedBox(height: 16),
              // Title
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Tiêu đề nhiệm vụ',
                  prefixIcon: Icon(Icons.title),
                  border: OutlineInputBorder(),
                  filled: true,
                  fillColor: AppColors.backgroundWhite,
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Vui lòng nhập tiêu đề';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              // Description
              TextFormField(
                controller: _descriptionController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Mô tả (tùy chọn)',
                  prefixIcon: Icon(Icons.description),
                  border: OutlineInputBorder(),
                  filled: true,
                  fillColor: AppColors.backgroundWhite,
                ),
              ),
              const SizedBox(height: 16),
              // Reward
              TextFormField(
                controller: _rewardController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Điểm thưởng',
                  prefixIcon: Icon(Icons.star),
                  border: OutlineInputBorder(),
                  filled: true,
                  fillColor: AppColors.backgroundWhite,
                  helperText: 'Số điểm trẻ sẽ nhận khi hoàn thành',
                ),
                validator: (value) {
                  if (value != null && value.isNotEmpty) {
                    final reward = int.tryParse(value);
                    if (reward == null || reward < 0) {
                      return 'Điểm thưởng phải là số dương';
                    }
                  }
                  return null;
                },
              ),
              const SizedBox(height: 32),
              // Submit button
              ElevatedButton(
                onPressed: _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text(
                  'Thêm nhiệm vụ',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

