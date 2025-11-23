import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/child_viewmodel.dart';
import '../../viewmodels/task_viewmodel.dart';
import '../../viewmodels/emotion_viewmodel.dart';
import '../../viewmodels/points_viewmodel.dart';
import '../../viewmodels/schedule_viewmodel.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/storage_service.dart';
import 'package:intl/intl.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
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
        await _loadChildData(_selectedChildId!);
      }
    }
  }

  Future<void> _loadChildData(int childId) async {
    final taskViewModel = Provider.of<TaskViewModel>(context, listen: false);
    final emotionViewModel = Provider.of<EmotionViewModel>(context, listen: false);
    final pointsViewModel = Provider.of<PointsViewModel>(context, listen: false);
    final scheduleViewModel = Provider.of<ScheduleViewModel>(context, listen: false);

    await Future.wait([
      taskViewModel.loadTasks(childId),
      emotionViewModel.loadEmotions(childId),
      pointsViewModel.loadPoints(childId),
      scheduleViewModel.loadSchedules(childId),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('Báo cáo'),
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: Colors.white,
      ),
      body: Consumer<ChildViewModel>(
        builder: (context, childViewModel, _) {
          if (childViewModel.children.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.analytics, size: 64, color: AppColors.textLight),
                  const SizedBox(height: 16),
                  Text(
                    'Chưa có dữ liệu báo cáo',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                ],
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Child selector
                DropdownButtonFormField<int>(
                  value: _selectedChildId,
                  decoration: const InputDecoration(
                    labelText: 'Chọn trẻ',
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
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _selectedChildId = value);
                      _loadChildData(value);
                    }
                  },
                ),
                const SizedBox(height: 24),
                if (_selectedChildId != null) ...[
                  _buildPointsCard(),
                  const SizedBox(height: 16),
                  _buildTasksCard(),
                  const SizedBox(height: 16),
                  _buildEmotionsCard(),
                  const SizedBox(height: 16),
                  _buildSchedulesCard(),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildPointsCard() {
    return Consumer<PointsViewModel>(
      builder: (context, pointsViewModel, _) {
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.star, color: AppColors.accentOrange),
                    const SizedBox(width: 8),
                    const Text(
                      'Điểm thưởng',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  '${pointsViewModel.totalPoints} điểm',
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: AppColors.accentOrange,
                  ),
                ),
                const SizedBox(height: 16),
                if (pointsViewModel.history.isNotEmpty)
                  ...pointsViewModel.history.take(5).map((record) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            Icon(
                              record.isPositive ? Icons.add_circle : Icons.remove_circle,
                              color: record.isPositive
                                  ? AppColors.success
                                  : AppColors.error,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                record.note ?? 'Không có ghi chú',
                                style: const TextStyle(fontSize: 14),
                              ),
                            ),
                            Text(
                              '${record.isPositive ? '+' : ''}${record.points}',
                              style: TextStyle(
                                color: record.isPositive
                                    ? AppColors.success
                                    : AppColors.error,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      )),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTasksCard() {
    return Consumer<TaskViewModel>(
      builder: (context, taskViewModel, _) {
        final pending = taskViewModel.pendingTasks.length;
        final completed = taskViewModel.completedTasks.length;
        final total = taskViewModel.tasks.length;

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.task, color: AppColors.primaryBlue),
                    const SizedBox(width: 8),
                    const Text(
                      'Nhiệm vụ',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _buildStatItem('Tổng', total.toString(), AppColors.primaryBlue),
                    ),
                    Expanded(
                      child: _buildStatItem('Chờ', pending.toString(), AppColors.warning),
                    ),
                    Expanded(
                      child: _buildStatItem('Hoàn thành', completed.toString(), AppColors.success),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildEmotionsCard() {
    return Consumer<EmotionViewModel>(
      builder: (context, emotionViewModel, _) {
        final recentEmotions = emotionViewModel.emotions.take(7).toList();

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.mood, color: AppColors.accentPink),
                    const SizedBox(width: 8),
                    const Text(
                      'Cảm xúc gần đây',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (recentEmotions.isEmpty)
                  const Text(
                    'Chưa có dữ liệu cảm xúc',
                    style: TextStyle(color: AppColors.textSecondary),
                  )
                else
                  ...recentEmotions.map((emotion) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            Icon(
                              _getMoodIcon(emotion.mood),
                              color: _getMoodColor(emotion.mood),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(emotion.moodDisplayName),
                            ),
                            Text(
                              DateFormat('dd/MM').format(DateTime.parse(emotion.date)),
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      )),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSchedulesCard() {
    return Consumer<ScheduleViewModel>(
      builder: (context, scheduleViewModel, _) {
        final todaySchedules = scheduleViewModel.getTodaySchedules();

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.schedule, color: AppColors.accentGreen),
                    const SizedBox(width: 8),
                    const Text(
                      'Lịch hôm nay',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (todaySchedules.isEmpty)
                  const Text(
                    'Không có lịch hôm nay',
                    style: TextStyle(color: AppColors.textSecondary),
                  )
                else
                  ...todaySchedules.map((schedule) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            Icon(
                              _getScheduleIcon(schedule.type),
                              color: _getScheduleColor(schedule.type),
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(schedule.typeDisplayName),
                            ),
                            Text(
                              '${schedule.startTime.substring(0, 5)} - ${schedule.endTime.substring(0, 5)}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      )),
              ],
            ),
          ),
        );
      },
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
}

