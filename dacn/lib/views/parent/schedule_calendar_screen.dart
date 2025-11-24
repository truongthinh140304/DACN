import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/schedule_viewmodel.dart';
import '../../viewmodels/task_viewmodel.dart';
import '../../viewmodels/child_viewmodel.dart';
import '../../widgets/schedule_calendar_widget.dart';
import '../../widgets/schedule_tile.dart';
import '../../widgets/task_tile.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/storage_service.dart';
import '../../core/utils/child_color_helper.dart';
import '../../models/schedule.dart';
import '../../models/task.dart';
import '../../models/child.dart';
import '../../repositories/schedule_repository.dart';
import '../../repositories/task_repository.dart';
import 'package:intl/intl.dart';
import '../../core/utils/date_utils.dart';

class ScheduleCalendarScreen extends StatefulWidget {
  final int? initialChildId;

  const ScheduleCalendarScreen({super.key, this.initialChildId});

  @override
  State<ScheduleCalendarScreen> createState() => _ScheduleCalendarScreenState();
}

class _ScheduleCalendarScreenState extends State<ScheduleCalendarScreen> {
  DateTime? _selectedDate;
  bool _isLoading = true;
  final StorageService _storageService = StorageService();
  List<Schedule> _allSchedules = [];
  List<Task> _allTasks = [];

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    
    final userData = await _storageService.getUserData();
    if (userData == null) {
      setState(() => _isLoading = false);
      return;
    }

    final childViewModel = Provider.of<ChildViewModel>(context, listen: false);
    final scheduleRepository = ScheduleRepository();
    final taskRepository = TaskRepository();

    // Load tất cả children
    await childViewModel.loadChildren(userData['id'] as int);

    // Load schedules và tasks cho tất cả children và combine lại
    _allSchedules = [];
    _allTasks = [];
    
    for (var child in childViewModel.children) {
      try {
        final schedules = await scheduleRepository.getSchedulesByChild(child.id);
        final tasks = await taskRepository.getTasksByChild(child.id);
        _allSchedules.addAll(schedules);
        _allTasks.addAll(tasks);
      } catch (e) {
        print('Error loading data for child ${child.id}: $e');
      }
    }
    
    setState(() => _isLoading = false);
  }

  List<Schedule> _getSchedulesForDate(DateTime date, List<Schedule> allSchedules) {
    return allSchedules.where((s) => DateUtilsHelper.isSameDay(s.date, date)).toList();
  }

  List<Task> _getTasksForDate(DateTime date, List<Task> allTasks) {
    return allTasks.where((task) {
      if (task.createdAt == null) return false;
      final taskDate = task.createdAt!;
      return taskDate.year == date.year &&
          taskDate.month == date.month &&
          taskDate.day == date.day;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('Lịch học'),
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
            tooltip: 'Làm mới',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Consumer<ChildViewModel>(
              builder: (context, childViewModel, _) {
                // Lấy schedules và tasks cho ngày được chọn
                final selectedSchedules = _selectedDate != null
                    ? _getSchedulesForDate(_selectedDate!, _allSchedules)
                    : [];
                final selectedTasks = _selectedDate != null
                    ? _getTasksForDate(_selectedDate!, _allTasks)
                    : [];

                return RefreshIndicator(
                  onRefresh: _loadData,
                  color: AppColors.primaryBlue,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Calendar Widget
                        ScheduleCalendarWidget(
                          schedules: _allSchedules,
                          tasks: _allTasks,
                          children: childViewModel.children,
                          onDateSelected: (date) {
                            // Delay setState để tránh lỗi during build
                            Future.microtask(() {
                              if (mounted) {
                                setState(() {
                                  _selectedDate = date;
                                });
                              }
                            });
                          },
                        ),
                        const SizedBox(height: 16),
                        // Legend - Chú thích màu của từng trẻ
                        if (childViewModel.children.isNotEmpty) ...[
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppColors.backgroundWhite,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.05),
                                  blurRadius: 10,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.info_outline,
                                      size: 20,
                                      color: AppColors.primaryBlue,
                                    ),
                                    const SizedBox(width: 8),
                                    const Text(
                                      'Chú thích màu',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Wrap(
                                  spacing: 16,
                                  runSpacing: 12,
                                  children: childViewModel.children.map((child) {
                                    final color = ChildColorHelper.getColorForChild(child.id);
                                    return Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Container(
                                          width: 16,
                                          height: 16,
                                          decoration: BoxDecoration(
                                            color: color,
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: Colors.white,
                                              width: 2,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          child.name,
                                          style: const TextStyle(
                                            fontSize: 14,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                      ],
                                    );
                                  }).toList(),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                        ],
                        
                        // Danh sách lịch học và nhiệm vụ của ngày được chọn
                        if (_selectedDate != null) ...[
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  AppColors.primaryBlue.withOpacity(0.1),
                                  AppColors.secondaryOrange.withOpacity(0.1),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    gradient: AppColors.primaryGradient,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(
                                    Icons.calendar_today,
                                    color: AppColors.textWhite,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    DateFormat('EEEE, dd MMMM yyyy', 'vi').format(_selectedDate!),
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          
                          // Schedules - Nhóm theo từng trẻ
                          if (selectedSchedules.isNotEmpty) ...[
                            const Text(
                              'Lịch học',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 12),
                            // Nhóm schedules theo childId
                            ...childViewModel.children.map((child) {
                              final childSchedules = selectedSchedules
                                  .where((s) => s.childId == child.id)
                                  .toList()
                                ..sort((a, b) => a.startTime.compareTo(b.startTime));
                              
                              if (childSchedules.isEmpty) {
                                return const SizedBox.shrink();
                              }
                              
                              final childColor = ChildColorHelper.getColorForChild(child.id);
                              
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Header cho từng trẻ
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 12,
                                    ),
                                    decoration: BoxDecoration(
                                      color: childColor.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: childColor.withOpacity(0.3),
                                        width: 1,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 12,
                                          height: 12,
                                          decoration: BoxDecoration(
                                            color: childColor,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Text(
                                          child.name,
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            color: childColor,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          '(${childSchedules.length} lịch)',
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  // Danh sách lịch học của trẻ
                                  ...childSchedules.map((schedule) => Padding(
                                    padding: const EdgeInsets.only(bottom: 12),
                                    child: ScheduleTile(schedule: schedule),
                                  )),
                                  const SizedBox(height: 16),
                                ],
                              );
                            }),
                            const SizedBox(height: 24),
                          ],
                          
                          // Tasks - Nhóm theo từng trẻ
                          if (selectedTasks.isNotEmpty) ...[
                            const Text(
                              'Nhiệm vụ',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 12),
                            // Nhóm tasks theo childId
                            ...childViewModel.children.map((child) {
                              final childTasks = selectedTasks
                                  .where((t) => t.childId == child.id)
                                  .toList();
                              
                              if (childTasks.isEmpty) {
                                return const SizedBox.shrink();
                              }
                              
                              final childColor = ChildColorHelper.getColorForChild(child.id);
                              
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Header cho từng trẻ
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 12,
                                    ),
                                    decoration: BoxDecoration(
                                      color: childColor.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: childColor.withOpacity(0.3),
                                        width: 1,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 12,
                                          height: 12,
                                          decoration: BoxDecoration(
                                            color: childColor,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Text(
                                          child.name,
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            color: childColor,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          '(${childTasks.length} nhiệm vụ)',
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  // Danh sách nhiệm vụ của trẻ
                                  ...childTasks.map((task) => Padding(
                                    padding: const EdgeInsets.only(bottom: 12),
                                    child: TaskTile(
                                      task: task,
                                      showCheckbox: false,
                                    ),
                                  )),
                                  const SizedBox(height: 16),
                                ],
                              );
                            }),
                          ],
                          
                          if (selectedSchedules.isEmpty && selectedTasks.isEmpty)
                            Container(
                              padding: const EdgeInsets.all(32),
                              decoration: BoxDecoration(
                                color: AppColors.backgroundWhite,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.05),
                                    blurRadius: 10,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.event_busy,
                                    size: 64,
                                    color: AppColors.textLight.withOpacity(0.5),
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    'Không có lịch học hoặc nhiệm vụ nào trong ngày này',
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: AppColors.textSecondary,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

