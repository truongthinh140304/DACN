import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/child_viewmodel.dart';
import '../../viewmodels/schedule_viewmodel.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/storage_service.dart';
import 'package:intl/intl.dart';

class AddScheduleScreen extends StatefulWidget {
  const AddScheduleScreen({super.key});

  @override
  State<AddScheduleScreen> createState() => _AddScheduleScreenState();
}

class _AddScheduleScreenState extends State<AddScheduleScreen> {
  final _formKey = GlobalKey<FormState>();
  final StorageService _storageService = StorageService();
  int? _selectedChildId;
  String? _selectedType;
  TimeOfDay? _startTime;
  TimeOfDay? _endTime;
  DateTime? _selectedDate;

  final List<String> _scheduleTypes = [
    'study',
    'play',
    'sleep',
    'meal',
    'other',
  ];

  final Map<String, String> _typeLabels = {
    'study': 'Học tập',
    'play': 'Vui chơi',
    'sleep': 'Ngủ',
    'meal': 'Ăn uống',
    'other': 'Khác',
  };

  @override
  void initState() {
    super.initState();
    _loadChildren();
    _selectedDate = DateTime.now();
  }

  Future<void> _loadChildren() async {
    final userData = await _storageService.getUserData();
    if (userData != null) {
      final childViewModel = Provider.of<ChildViewModel>(context, listen: false);
      await childViewModel.loadChildren(userData['id'] as int);
    }
  }

  Future<void> _selectStartTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: _startTime ?? TimeOfDay.now(),
    );
    if (time != null) {
      setState(() => _startTime = time);
    }
  }

  Future<void> _selectEndTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: _endTime ?? TimeOfDay.now(),
    );
    if (time != null) {
      setState(() => _endTime = time);
    }
  }

  Future<void> _selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date != null) {
      setState(() => _selectedDate = date);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedChildId == null ||
        _selectedType == null ||
        _startTime == null ||
        _endTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng điền đầy đủ thông tin'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final startTimeStr =
        '${_startTime!.hour.toString().padLeft(2, '0')}:${_startTime!.minute.toString().padLeft(2, '0')}:00';
    final endTimeStr =
        '${_endTime!.hour.toString().padLeft(2, '0')}:${_endTime!.minute.toString().padLeft(2, '0')}:00';
    final dateStr = DateFormat('yyyy-MM-dd').format(_selectedDate!);

    final scheduleViewModel =
        Provider.of<ScheduleViewModel>(context, listen: false);
    final success = await scheduleViewModel.createSchedule(
      childId: _selectedChildId!,
      type: _selectedType!,
      startTime: startTimeStr,
      endTime: endTimeStr,
      date: dateStr,
    );

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Thêm lịch thành công'),
          backgroundColor: AppColors.success,
        ),
      );
      Navigator.of(context).pop();
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(scheduleViewModel.errorMessage ?? 'Thêm lịch thất bại'),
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
        title: const Text('Thêm lịch'),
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
              // Type selection
              DropdownButtonFormField<String>(
                value: _selectedType,
                decoration: const InputDecoration(
                  labelText: 'Loại hoạt động',
                  prefixIcon: Icon(Icons.category),
                  border: OutlineInputBorder(),
                  filled: true,
                  fillColor: AppColors.backgroundWhite,
                ),
                items: _scheduleTypes.map((type) {
                  return DropdownMenuItem(
                    value: type,
                    child: Text(_typeLabels[type]!),
                  );
                }).toList(),
                onChanged: (value) => setState(() => _selectedType = value),
                validator: (value) {
                  if (value == null) {
                    return 'Vui lòng chọn loại hoạt động';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              // Date selection
              InkWell(
                onTap: _selectDate,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Ngày',
                    prefixIcon: Icon(Icons.calendar_today),
                    border: OutlineInputBorder(),
                    filled: true,
                    fillColor: AppColors.backgroundWhite,
                  ),
                  child: Text(
                    _selectedDate != null
                        ? DateFormat('dd/MM/yyyy').format(_selectedDate!)
                        : 'Chọn ngày',
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // Start time
              InkWell(
                onTap: _selectStartTime,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Giờ bắt đầu',
                    prefixIcon: Icon(Icons.access_time),
                    border: OutlineInputBorder(),
                    filled: true,
                    fillColor: AppColors.backgroundWhite,
                  ),
                  child: Text(
                    _startTime != null
                        ? _startTime!.format(context)
                        : 'Chọn giờ bắt đầu',
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // End time
              InkWell(
                onTap: _selectEndTime,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Giờ kết thúc',
                    prefixIcon: Icon(Icons.access_time),
                    border: OutlineInputBorder(),
                    filled: true,
                    fillColor: AppColors.backgroundWhite,
                  ),
                  child: Text(
                    _endTime != null
                        ? _endTime!.format(context)
                        : 'Chọn giờ kết thúc',
                  ),
                ),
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
                  'Thêm lịch',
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

