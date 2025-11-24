import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/task_viewmodel.dart';
import '../../viewmodels/child_viewmodel.dart';
import '../../viewmodels/points_viewmodel.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/storage_service.dart';
import '../../widgets/task_tile.dart';
import '../../widgets/password_confirm_dialog.dart';
import 'add_task_for_child_screen.dart';

class TasksForKidsScreen extends StatefulWidget {
  const TasksForKidsScreen({super.key});

  @override
  State<TasksForKidsScreen> createState() => _TasksForKidsScreenState();
}

class _TasksForKidsScreenState extends State<TasksForKidsScreen> {
  final StorageService _storageService = StorageService();
  int? _selectedChildId;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final userData = await _storageService.getUserData();
    if (userData != null) {
      final childViewModel = Provider.of<ChildViewModel>(context, listen: false);
      await childViewModel.loadChildren(userData['id'] as int);
      if (childViewModel.children.isNotEmpty) {
        _selectedChildId = childViewModel.children.first.id;
        final taskViewModel = Provider.of<TaskViewModel>(context, listen: false);
        await taskViewModel.loadTasks(_selectedChildId!);
      }
    }
  }

  Future<void> _navigateToAddTask() async {
    if (_selectedChildId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng chọn trẻ trước'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final result = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => AddTaskForChildScreen(
          childId: _selectedChildId!,
        ),
      ),
    );

    // Reload tasks if a new task was added
    if (result == true && mounted && _selectedChildId != null) {
      final taskViewModel = Provider.of<TaskViewModel>(context, listen: false);
      await taskViewModel.loadTasks(_selectedChildId!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('Nhiệm vụ của tôi'),
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: Colors.white,
      ),
      floatingActionButton: _selectedChildId != null
          ? FloatingActionButton.extended(
              onPressed: _navigateToAddTask,
              backgroundColor: AppColors.primaryBlue,
              icon: const Icon(Icons.add_task, color: Colors.white),
              label: const Text(
                'Thêm nhiệm vụ',
                style: TextStyle(color: Colors.white),
              ),
            )
          : null,
      body: Consumer<TaskViewModel>(
        builder: (context, taskViewModel, _) {
          if (taskViewModel.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final pendingTasks = taskViewModel.pendingTasks;
          final completedTasks = taskViewModel.completedTasks;

          return DefaultTabController(
            length: 2,
            child: Column(
              children: [
                Container(
                  color: AppColors.backgroundWhite,
                  child: TabBar(
                    labelColor: AppColors.primaryBlue,
                    unselectedLabelColor: AppColors.textLight,
                    indicatorColor: AppColors.primaryBlue,
                    tabs: const [
                      Tab(
                        icon: Icon(Icons.pending),
                        text: 'Chờ thực hiện',
                      ),
                      Tab(
                        icon: Icon(Icons.check_circle),
                        text: 'Đã hoàn thành',
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      // Pending tasks
                      pendingTasks.isEmpty
                          ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.task_alt_outlined,
                                    size: 80,
                                    color: AppColors.textLight,
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    'Không có nhiệm vụ nào',
                                    style: TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 18,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Hãy chờ phụ huynh thêm nhiệm vụ nhé!',
                                    style: TextStyle(
                                      color: AppColors.textLight,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : RefreshIndicator(
                              onRefresh: () async {
                                if (_selectedChildId != null) {
                                  await taskViewModel.loadTasks(_selectedChildId!);
                                }
                              },
                              child: ListView.builder(
                                padding: const EdgeInsets.all(16),
                                itemCount: pendingTasks.length,
                                itemBuilder: (context, index) {
                                  final task = pendingTasks[index];
                                  return TaskTile(
                                    task: task,
                                    isChildView: true,
                                    onComplete: () async {
                                      // Show password confirmation dialog
                                      final password = await PasswordConfirmDialog.show(
                                        context,
                                        title: 'Xác nhận hoàn thành',
                                        message: 'Vui lòng nhập mật khẩu của phụ huynh để xác nhận hoàn thành nhiệm vụ "${task.title}" và nhận ${task.reward} điểm thưởng.',
                                      );

                                      if (password == null || !mounted) {
                                        return; // User cancelled
                                      }

                                      // Complete task with password
                                      final success = await taskViewModel.completeTask(task.id, password);
                                      
                                      if (mounted) {
                                        if (success) {
                                          // Đợi một chút để backend xử lý xong
                                          await Future.delayed(const Duration(milliseconds: 500));
                                          
                                          // Reload points
                                          final pointsViewModel = Provider.of<PointsViewModel>(
                                            context,
                                            listen: false,
                                          );
                                          await pointsViewModel.loadPoints(_selectedChildId!);
                                          
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                'Hoàn thành! +${task.reward} điểm ⭐',
                                              ),
                                              backgroundColor: AppColors.success,
                                              behavior: SnackBarBehavior.floating,
                                              shape: RoundedRectangleBorder(
                                                borderRadius: BorderRadius.circular(10),
                                              ),
                                              duration: const Duration(seconds: 2),
                                            ),
                                          );
                                          await _loadData();
                                        } else {
                                          // Show error message
                                          String errorMsg = 'Mật khẩu không đúng. Vui lòng thử lại.';
                                          if (taskViewModel.errorMessage != null) {
                                            if (taskViewModel.errorMessage!.contains('password') || 
                                                taskViewModel.errorMessage!.contains('Password')) {
                                              errorMsg = 'Mật khẩu không đúng. Vui lòng thử lại.';
                                            } else {
                                              errorMsg = taskViewModel.errorMessage!;
                                            }
                                          }
                                          
                                          // Show error dialog
                                          final retryPassword = await PasswordConfirmDialog.show(
                                            context,
                                            title: 'Xác nhận hoàn thành',
                                            message: 'Vui lòng nhập mật khẩu của phụ huynh để xác nhận hoàn thành nhiệm vụ "${task.title}" và nhận ${task.reward} điểm thưởng.',
                                            errorMessage: errorMsg,
                                          );

                                          if (retryPassword != null && mounted) {
                                            // Retry with new password
                                            final retrySuccess = await taskViewModel.completeTask(task.id, retryPassword);
                                            if (retrySuccess && mounted) {
                                              // Đợi một chút để backend xử lý xong
                                              await Future.delayed(const Duration(milliseconds: 500));
                                              
                                              final pointsViewModel = Provider.of<PointsViewModel>(
                                                context,
                                                listen: false,
                                              );
                                              await pointsViewModel.loadPoints(_selectedChildId!);
                                              
                                              ScaffoldMessenger.of(context).showSnackBar(
                                                SnackBar(
                                                  content: Text(
                                                    'Hoàn thành! +${task.reward} điểm ⭐',
                                                  ),
                                                  backgroundColor: AppColors.success,
                                                  behavior: SnackBarBehavior.floating,
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius: BorderRadius.circular(10),
                                                  ),
                                                  duration: const Duration(seconds: 2),
                                                ),
                                              );
                                              await _loadData();
                                            } else if (mounted) {
                                              ScaffoldMessenger.of(context).showSnackBar(
                                                SnackBar(
                                                  content: Text(
                                                    taskViewModel.errorMessage ?? 'Có lỗi xảy ra',
                                                  ),
                                                  backgroundColor: AppColors.error,
                                                  behavior: SnackBarBehavior.floating,
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius: BorderRadius.circular(10),
                                                  ),
                                                ),
                                              );
                                            }
                                          }
                                        }
                                      }
                                    },
                                  );
                                },
                              ),
                            ),
                      // Completed tasks
                      completedTasks.isEmpty
                          ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.check_circle_outline,
                                    size: 80,
                                    color: AppColors.textLight,
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    'Chưa hoàn thành nhiệm vụ nào',
                                    style: TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 18,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Hãy hoàn thành nhiệm vụ để nhận điểm thưởng!',
                                    style: TextStyle(
                                      color: AppColors.textLight,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : RefreshIndicator(
                              onRefresh: () async {
                                if (_selectedChildId != null) {
                                  await taskViewModel.loadTasks(_selectedChildId!);
                                }
                              },
                              child: ListView.builder(
                                padding: const EdgeInsets.all(16),
                                itemCount: completedTasks.length,
                                itemBuilder: (context, index) {
                                  final task = completedTasks[index];
                                  return TaskTile(
                                    task: task,
                                    isChildView: true,
                                    showCheckbox: false,
                                  );
                                },
                              ),
                            ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

