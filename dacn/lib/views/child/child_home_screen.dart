import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/child_viewmodel.dart';
import '../../viewmodels/task_viewmodel.dart';
import '../../viewmodels/schedule_viewmodel.dart';
import '../../viewmodels/emotion_viewmodel.dart';
import '../../viewmodels/points_viewmodel.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/storage_service.dart';
import 'package:intl/intl.dart';

class ChildHomeScreen extends StatefulWidget {
  const ChildHomeScreen({super.key});

  @override
  State<ChildHomeScreen> createState() => _ChildHomeScreenState();
}

class _ChildHomeScreenState extends State<ChildHomeScreen> {
  final StorageService _storageService = StorageService();
  int? _selectedChildId;
  int _selectedIndex = 0;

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
        childViewModel.selectChild(childViewModel.children.first);
        await _loadChildData(_selectedChildId!);
      }
    }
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        title: Consumer<ChildViewModel>(
          builder: (context, childViewModel, _) {
            return Text(
              childViewModel.selectedChild?.name ?? 'KidTime',
            );
          },
        ),
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: Colors.white,
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          _buildDashboard(),
          _buildTasksView(),
          _buildRewardStore(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        selectedItemColor: AppColors.primaryBlue,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Trang chủ',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.task),
            label: 'Nhiệm vụ',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.star),
            label: 'Cửa hàng',
          ),
        ],
      ),
    );
  }

  Widget _buildDashboard() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Points card
          Consumer<PointsViewModel>(
            builder: (context, pointsViewModel, _) {
              return Card(
                color: AppColors.accentOrange,
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Row(
                    children: [
                      const Icon(Icons.star, color: Colors.white, size: 40),
                      const SizedBox(width: 16),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Điểm thưởng',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            '${pointsViewModel.totalPoints} điểm',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 24),
          // Today's schedule
          Text(
            'Lịch hôm nay',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 16),
          Consumer<ScheduleViewModel>(
            builder: (context, scheduleViewModel, _) {
              final todaySchedules = scheduleViewModel.getTodaySchedules();
              if (todaySchedules.isEmpty) {
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Center(
                      child: Text(
                        'Không có lịch hôm nay',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    ),
                  ),
                );
              }
              return Column(
                children: todaySchedules.map((schedule) {
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: _getScheduleColor(schedule.type),
                        child: Icon(
                          _getScheduleIcon(schedule.type),
                          color: Colors.white,
                        ),
                      ),
                      title: Text(
                        schedule.typeDisplayName,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        '${schedule.startTime.substring(0, 5)} - ${schedule.endTime.substring(0, 5)}',
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
          const SizedBox(height: 24),
          // Emotion
          Text(
            'Cảm xúc hôm nay',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 16),
          Consumer<EmotionViewModel>(
            builder: (context, emotionViewModel, _) {
              final todayEmotion = emotionViewModel.getTodayEmotion();
              if (todayEmotion == null) {
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.mood, size: 40, color: AppColors.textLight),
                        const SizedBox(width: 16),
                        Text(
                          'Chưa ghi nhận cảm xúc',
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                );
              }
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      Icon(
                        _getMoodIcon(todayEmotion.mood),
                        size: 40,
                        color: _getMoodColor(todayEmotion.mood),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              todayEmotion.moodDisplayName,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            if (todayEmotion.note != null)
                              Text(
                                todayEmotion.note!,
                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 14,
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
        ],
      ),
    );
  }

  Widget _buildTasksView() {
    return Consumer<TaskViewModel>(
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
              TabBar(
                labelColor: AppColors.primaryBlue,
                tabs: const [
                  Tab(text: 'Chờ thực hiện'),
                  Tab(text: 'Đã hoàn thành'),
                ],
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
                                  Icons.task_alt,
                                  size: 64,
                                  color: AppColors.textLight,
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'Không có nhiệm vụ nào',
                                  style: TextStyle(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: pendingTasks.length,
                            itemBuilder: (context, index) {
                              final task = pendingTasks[index];
                              return Card(
                                margin: const EdgeInsets.only(bottom: 12),
                                child: ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor: AppColors.warning,
                                    child: const Icon(
                                      Icons.pending,
                                      color: Colors.white,
                                    ),
                                  ),
                                  title: Text(
                                    task.title,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  subtitle: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      if (task.description != null)
                                        Text(task.description!),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.star,
                                            size: 16,
                                            color: AppColors.accentOrange,
                                          ),
                                          const SizedBox(width: 4),
                                          Text('${task.reward} điểm'),
                                        ],
                                      ),
                                    ],
                                  ),
                                  trailing: ElevatedButton(
                                    onPressed: () async {
                                      final success = await taskViewModel
                                          .completeTask(task.id);
                                      if (success && mounted) {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          const SnackBar(
                                            content: Text('Hoàn thành nhiệm vụ!'),
                                            backgroundColor: AppColors.success,
                                          ),
                                        );
                                        await _loadChildData(_selectedChildId!);
                                      }
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.success,
                                      foregroundColor: Colors.white,
                                    ),
                                    child: const Text('Hoàn thành'),
                                  ),
                                ),
                              );
                            },
                          ),
                    // Completed tasks
                    completedTasks.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.check_circle_outline,
                                  size: 64,
                                  color: AppColors.textLight,
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'Chưa hoàn thành nhiệm vụ nào',
                                  style: TextStyle(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: completedTasks.length,
                            itemBuilder: (context, index) {
                              final task = completedTasks[index];
                              return Card(
                                margin: const EdgeInsets.only(bottom: 12),
                                child: ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor: AppColors.success,
                                    child: const Icon(
                                      Icons.check,
                                      color: Colors.white,
                                    ),
                                  ),
                                  title: Text(
                                    task.title,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  subtitle: task.description != null
                                      ? Text(task.description!)
                                      : null,
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.star,
                                        color: AppColors.accentOrange,
                                      ),
                                      const SizedBox(width: 4),
                                      Text('+${task.reward}'),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildRewardStore() {
    return Consumer<PointsViewModel>(
      builder: (context, pointsViewModel, _) {
        final rewards = [
          {'name': 'Xem TV 30 phút', 'points': 50, 'icon': Icons.tv},
          {'name': 'Chơi game 1 giờ', 'points': 100, 'icon': Icons.sports_esports},
          {'name': 'Đi công viên', 'points': 150, 'icon': Icons.park},
          {'name': 'Mua đồ chơi nhỏ', 'points': 200, 'icon': Icons.toys},
          {'name': 'Đi xem phim', 'points': 300, 'icon': Icons.movie},
        ];

        return Column(
          children: [
            Card(
              margin: const EdgeInsets.all(16),
              color: AppColors.primaryBlue,
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Row(
                  children: [
                    const Icon(Icons.star, color: Colors.white, size: 40),
                    const SizedBox(width: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Điểm hiện có',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          '${pointsViewModel.totalPoints} điểm',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: rewards.length,
                itemBuilder: (context, index) {
                  final reward = rewards[index];
                  final canAfford = pointsViewModel.totalPoints >=
                      reward['points'] as int;

                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: AppColors.primaryBlue,
                        child: Icon(
                          reward['icon'] as IconData,
                          color: Colors.white,
                        ),
                      ),
                      title: Text(
                        reward['name'] as String,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Row(
                        children: [
                          Icon(
                            Icons.star,
                            size: 16,
                            color: AppColors.accentOrange,
                          ),
                          const SizedBox(width: 4),
                          Text('${reward['points']} điểm'),
                        ],
                      ),
                      trailing: ElevatedButton(
                        onPressed: canAfford
                            ? () async {
                                final success = await pointsViewModel.addPoints(
                                  childId: _selectedChildId!,
                                  points: -(reward['points'] as int),
                                  note: 'Đổi thưởng: ${reward['name']}',
                                );
                                if (success && mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                          'Đã đổi thưởng: ${reward['name']}'),
                                      backgroundColor: AppColors.success,
                                    ),
                                  );
                                }
                              }
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: canAfford
                              ? AppColors.success
                              : AppColors.textLight,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Đổi'),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  IconData _getScheduleIcon(String type) {
    switch (type) {
      case 'study':
        return Icons.school;
      case 'play':
        return Icons.sports_esports;
      case 'sleep':
        return Icons.bedtime;
      case 'meal':
        return Icons.restaurant;
      default:
        return Icons.event;
    }
  }

  Color _getScheduleColor(String type) {
    switch (type) {
      case 'study':
        return AppColors.primaryBlue;
      case 'play':
        return AppColors.accentGreen;
      case 'sleep':
        return AppColors.accentPurple;
      case 'meal':
        return AppColors.accentOrange;
      default:
        return AppColors.textSecondary;
    }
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

