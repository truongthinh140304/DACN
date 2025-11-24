import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/child_viewmodel.dart';
import '../../viewmodels/task_viewmodel.dart';
import '../../viewmodels/schedule_viewmodel.dart';
import '../../viewmodels/emotion_viewmodel.dart';
import '../../viewmodels/points_viewmodel.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/date_utils.dart';
import '../../models/schedule.dart';
import '../../widgets/custom_card.dart';
import '../../widgets/task_tile.dart';
import '../../widgets/schedule_tile.dart';
import '../../widgets/password_confirm_dialog.dart';
import '../../widgets/custom_button.dart';
import 'emotion_picker_screen.dart';
import 'tasks_for_kids_screen.dart';
import 'reward_store_screen.dart';
import 'learning_schedule_screen.dart';
import '../parent/schedule_calendar_screen.dart';

class ChildHomeScreen extends StatefulWidget {
  const ChildHomeScreen({super.key});

  @override
  State<ChildHomeScreen> createState() => _ChildHomeScreenState();
}

class _ChildHomeScreenState extends State<ChildHomeScreen> {
  int? _selectedChildId;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final childViewModel = Provider.of<ChildViewModel>(context, listen: false);
    final selectedChild = childViewModel.selectedChild;
    
    if (selectedChild == null) {
      // Nếu chưa có trẻ được chọn, quay lại màn hình chọn trẻ
      if (mounted) {
        Navigator.of(context).pop();
      }
      return;
    }
    
    _selectedChildId = selectedChild.id;
    await _loadChildData(_selectedChildId!);
  }

  Future<void> _loadChildData(int childId) async {
    final taskViewModel = Provider.of<TaskViewModel>(context, listen: false);
    final scheduleViewModel = Provider.of<ScheduleViewModel>(context, listen: false);
    final emotionViewModel = Provider.of<EmotionViewModel>(context, listen: false);
    final pointsViewModel = Provider.of<PointsViewModel>(context, listen: false);

    await Future.wait([
      taskViewModel.loadTasks(childId),
      scheduleViewModel.loadSchedules(childId),
      emotionViewModel.loadEmotions(childId),
      pointsViewModel.loadPoints(childId),
    ]);
  }

  Future<void> _refreshSchedules() async {
    if (!mounted || _selectedChildId == null) return;
    final scheduleViewModel = Provider.of<ScheduleViewModel>(
      context,
      listen: false,
    );
    await scheduleViewModel.loadSchedules(_selectedChildId!);
  }

  Future<void> _openScheduleCalendar() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ScheduleCalendarScreen(),
      ),
    );
    await _refreshSchedules();
  }

  String _formatScheduleDateLabel(String rawDate) {
    try {
      final parsed = DateTime.parse(rawDate).toLocal();
      final formatted = DateFormat('EEEE, dd/MM', 'vi').format(parsed);
      return formatted[0].toUpperCase() + formatted.substring(1);
    } catch (_) {
      return rawDate;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          _buildDashboard(),
          const TasksForKidsScreen(),
          const RewardStoreScreen(),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: (index) => setState(() => _selectedIndex = index),
          selectedItemColor: AppColors.primaryBlue,
          unselectedItemColor: AppColors.textLight,
          backgroundColor: AppColors.backgroundWhite,
          type: BottomNavigationBarType.fixed,
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_rounded),
              activeIcon: Icon(Icons.home),
              label: 'Trang chủ',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.task_outlined),
              activeIcon: Icon(Icons.task),
              label: 'Nhiệm vụ',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.star_outline),
              activeIcon: Icon(Icons.star),
              label: 'Cửa hàng',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDashboard() {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Consumer<ChildViewModel>(
            builder: (context, childViewModel, _) {
              final child = childViewModel.selectedChild;
              if (child == null) {
                return const SizedBox.shrink();
              }

              return Container(
                padding: const EdgeInsets.all(20),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.primaryBlue, AppColors.primaryBlueLight],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(30),
                    bottomRight: Radius.circular(30),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Back button
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () => Navigator.of(context).pop(),
                          borderRadius: BorderRadius.circular(24),
                          child: Container(
                            width: 48,
                            height: 48,
                            alignment: Alignment.center,
                            child: const Icon(
                              Icons.arrow_back_ios,
                              color: AppColors.textWhite,
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.3),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              child.name[0].toUpperCase(),
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textWhite,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Xin chào! 👋',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: AppColors.textWhite,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                child.name,
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textWhite,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Points card and Start Learning button
                Row(
                  children: [
                    // Points card
                    Expanded(
                      child: Consumer<PointsViewModel>(
                        builder: (context, pointsViewModel, _) {
                          return SizedBox(
                            height: 120,
                            child: CustomCard(
                              margin: EdgeInsets.zero,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 14,
                              ),
                              useGradient: true,
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Container(
                                    width: 52,
                                    height: 52,
                                    decoration: BoxDecoration(
                                      gradient: AppColors.secondaryGradient,
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppColors.secondaryOrange.withOpacity(0.3),
                                          blurRadius: 12,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: const Icon(
                                      Icons.star,
                                      color: AppColors.textWhite,
                                      size: 28,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          'Điểm thưởng',
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          '${pointsViewModel.totalPoints}',
                                          style: const TextStyle(
                                            fontSize: 22,
                                            fontWeight: FontWeight.w900,
                                            color: AppColors.accentYellow,
                                            height: 1.0,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        const Text(
                                          'điểm',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Bắt đầu học button
                    Expanded(
                      child: Consumer<ScheduleViewModel>(
                        builder: (context, scheduleViewModel, _) {
                          return Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: () {
                                final todaySchedules = scheduleViewModel.getTodaySchedules();
                                final studySchedules = todaySchedules
                                    .where((schedule) => schedule.type == 'study')
                                    .toList();
                                
                                if (studySchedules.isEmpty) {
                                  // Hiển thị thông báo không có lịch học
                                  showDialog(
                                    context: context,
                                    builder: (context) => AlertDialog(
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      title: Row(
                                        children: [
                                          Icon(
                                            Icons.info_outline,
                                            color: AppColors.primaryBlue,
                                          ),
                                          const SizedBox(width: 12),
                                          const Text(
                                            'Thông báo',
                                            style: TextStyle(
                                              fontSize: 20,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                      content: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.school_outlined,
                                            size: 64,
                                            color: AppColors.textLight,
                                          ),
                                          const SizedBox(height: 16),
                                          const Text(
                                            'Không có lịch học',
                                            style: TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          Text(
                                            'Hôm nay không có lịch học tập nào được lên kế hoạch.',
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              fontSize: 14,
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () => Navigator.of(context).pop(),
                                          style: TextButton.styleFrom(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 24,
                                              vertical: 12,
                                            ),
                                            minimumSize: const Size(80, 48),
                                          ),
                                          child: Text(
                                            'Đóng',
                                            style: TextStyle(
                                              color: AppColors.primaryBlue,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                } else {
                                  // Điều hướng đến màn hình học theo lịch
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => const LearningScheduleScreen(),
                                    ),
                                  );
                                }
                              },
                              borderRadius: BorderRadius.circular(16),
                              child: Container(
                                height: 120,
                                decoration: BoxDecoration(
                                  gradient: AppColors.primaryGradient,
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.primaryBlue.withOpacity(0.3),
                                      blurRadius: 12,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(
                                      Icons.play_circle_filled,
                                      color: AppColors.textWhite,
                                      size: 40,
                                    ),
                                    const SizedBox(height: 8),
                                    const Text(
                                      'Bắt đầu\nhọc',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: AppColors.textWhite,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        height: 1.2,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                // Today's schedule
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Lịch hôm nay 📅',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: _openScheduleCalendar,
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        minimumSize: const Size(48, 48),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      icon: const Icon(Icons.calendar_today, size: 18),
                      label: const Text('Xem tất cả'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Consumer<ScheduleViewModel>(
                  builder: (context, scheduleViewModel, _) {
                    final todaySchedules =
                        scheduleViewModel.getTodaySchedules().take(3).toList();
                    final upcomingSchedules = todaySchedules.isEmpty
                        ? scheduleViewModel.getUpcomingSchedules(limit: 3)
                        : const <Schedule>[];
                    final displaySchedules = todaySchedules.isNotEmpty
                        ? todaySchedules
                        : upcomingSchedules;
                    final showingUpcoming = todaySchedules.isEmpty;

                    if (displaySchedules.isEmpty) {
                      return CustomCard(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 28,
                        ),
                        child: Column(
                          children: [
                            Icon(
                              Icons.event_busy_outlined,
                              size: 64,
                              color: AppColors.textLight,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Chưa có lịch nào',
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Nhấn "Thêm lịch" ở Trang chủ để tạo lịch cho bé nhé!',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: AppColors.textLight,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 20),
                            CustomButton(
                              text: 'Mở lịch',
                              height: 50,
                              onPressed: _openScheduleCalendar,
                            ),
                          ],
                        ),
                      );
                    }

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (showingUpcoming)
                          Padding(
                            padding: const EdgeInsets.only(left: 8, bottom: 8),
                            child: Text(
                              'Hiển thị lịch sắp tới',
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 13,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ),
                        ...displaySchedules.map(
                          (schedule) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (showingUpcoming)
                                  Padding(
                                    padding: const EdgeInsets.only(
                                      left: 4,
                                      bottom: 6,
                                    ),
                                    child: Text(
                                      _formatScheduleDateLabel(schedule.date),
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ),
                                ScheduleTile(schedule: schedule),
                              ],
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 24),
                // Today's tasks
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Nhiệm vụ hôm nay ✨',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () => setState(() => _selectedIndex = 1),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        minimumSize: const Size(48, 48),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      icon: const Icon(Icons.arrow_forward, size: 18),
                      label: const Text('Xem tất cả'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Consumer<TaskViewModel>(
                  builder: (context, taskViewModel, _) {
                    final pendingTasks = taskViewModel.pendingTasks;
                    if (pendingTasks.isEmpty) {
                      return CustomCard(
                        padding: const EdgeInsets.all(32),
                        child: Column(
                          children: [
                            Icon(
                              Icons.task_alt_outlined,
                              size: 64,
                              color: AppColors.textLight,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Không có nhiệm vụ nào',
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      );
                    }
                    return Column(
                      children: pendingTasks.take(3).map((task) {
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
                                    content: Text('Hoàn thành! +${task.reward} điểm ⭐'),
                                    backgroundColor: AppColors.success,
                                    behavior: SnackBarBehavior.floating,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    duration: const Duration(seconds: 2),
                                  ),
                                );
                                await _loadChildData(_selectedChildId!);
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
                                
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(errorMsg),
                                    backgroundColor: AppColors.error,
                                    behavior: SnackBarBehavior.floating,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                );
                              }
                            }
                          },
                        );
                      }).toList(),
                    );
                  },
                ),
                const SizedBox(height: 24),
                // Emotion card
                Text(
                  'Cảm xúc hôm nay 😊',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                Consumer<EmotionViewModel>(
                  builder: (context, emotionViewModel, _) {
                    final todayEmotion = emotionViewModel.getTodayEmotion();
                    return CustomCard(
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const EmotionPickerScreen(),
                          ),
                        );
                      },
                      padding: const EdgeInsets.all(20),
                      child: Row(
                        children: [
                          Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              color: todayEmotion != null
                                  ? _getMoodColor(todayEmotion.mood).withOpacity(0.1)
                                  : AppColors.primaryBlue.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Icon(
                              todayEmotion != null
                                  ? _getMoodIcon(todayEmotion.mood)
                                  : Icons.mood_outlined,
                              size: 32,
                              color: todayEmotion != null
                                  ? _getMoodColor(todayEmotion.mood)
                                  : AppColors.primaryBlue,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  todayEmotion != null
                                      ? todayEmotion.moodDisplayName
                                      : 'Chưa ghi nhận cảm xúc',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                if (todayEmotion?.note != null) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    todayEmotion!.note!,
                                    style: TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 14,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ],
                            ),
                          ),
                          Icon(
                            Icons.arrow_forward_ios,
                            size: 16,
                            color: AppColors.textLight,
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ],
    );
  }

  IconData _getMoodIcon(String mood) {
    switch (mood) {
      case 'happy':
        return Icons.sentiment_very_satisfied;
      case 'sad':
        return Icons.sentiment_very_dissatisfied;
      case 'angry':
        return Icons.sentiment_very_dissatisfied;
      case 'excited':
        return Icons.sentiment_satisfied_alt;
      case 'calm':
        return Icons.sentiment_neutral;
      case 'tired':
        return Icons.sentiment_dissatisfied;
      case 'anxious':
        return Icons.sentiment_dissatisfied;
      default:
        return Icons.mood;
    }
  }

  Color _getMoodColor(String mood) {
    switch (mood) {
      case 'happy':
        return AppColors.moodHappy;
      case 'sad':
        return AppColors.moodSad;
      case 'angry':
        return AppColors.moodAngry;
      case 'excited':
        return AppColors.moodExcited;
      case 'calm':
        return AppColors.moodCalm;
      case 'tired':
        return AppColors.moodTired;
      case 'anxious':
        return AppColors.moodAnxious;
      default:
        return AppColors.textSecondary;
    }
  }
}
