import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../viewmodels/child_viewmodel.dart';
import '../../viewmodels/task_viewmodel.dart';
import '../../viewmodels/emotion_viewmodel.dart';
import '../../viewmodels/points_viewmodel.dart';
import '../../viewmodels/schedule_viewmodel.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/storage_service.dart';
import '../../widgets/custom_card.dart';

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
        title: const Text('Báo cáo & Thống kê'),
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

          return Consumer4<TaskViewModel, EmotionViewModel, PointsViewModel, ScheduleViewModel>(
            builder: (context, taskViewModel, emotionViewModel, pointsViewModel, scheduleViewModel, _) {
              return RefreshIndicator(
                onRefresh: () async {
                  if (_selectedChildId != null) {
                    await _loadChildData(_selectedChildId!);
                  }
                },
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Child selector
                      CustomCard(
                        padding: const EdgeInsets.all(16),
                        child: DropdownButtonFormField<int>(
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
                          onChanged: (value) async {
                            setState(() => _selectedChildId = value);
                            if (value != null) {
                              await _loadChildData(value);
                            }
                          },
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Statistics Cards
                      Text(
                        'Thống kê tổng quan',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _buildStatCard(
                              'Nhiệm vụ hoàn thành',
                              '${taskViewModel.completedTasks.length}',
                              Icons.task_alt,
                              AppColors.accentGreen,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildStatCard(
                              'Tổng điểm',
                              '${pointsViewModel.totalPoints}',
                              Icons.star,
                              AppColors.accentYellow,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _buildStatCard(
                              'Lịch trình hôm nay',
                              '${scheduleViewModel.getTodaySchedules().length}',
                              Icons.schedule,
                              AppColors.primaryBlue,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildStatCard(
                              'Cảm xúc đã ghi',
                              '${emotionViewModel.emotions.length}',
                              Icons.mood,
                              AppColors.accentPink,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      // Task Completion Chart
                      if (taskViewModel.tasks.isNotEmpty) ...[
                        Text(
                          'Biểu đồ nhiệm vụ',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildTaskChart(taskViewModel),
                        const SizedBox(height: 24),
                      ],
                      // Emotion Chart
                      if (emotionViewModel.emotions.isNotEmpty) ...[
                        Text(
                          'Biểu đồ cảm xúc',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildEmotionChart(emotionViewModel),
                        const SizedBox(height: 24),
                      ],
                      // Schedule Pie Chart
                      if (scheduleViewModel.schedules.isNotEmpty) ...[
                        Text(
                          'Phân bổ thời gian',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildSchedulePieChart(scheduleViewModel),
                      ],
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return CustomCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            value,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskChart(TaskViewModel taskViewModel) {
    final completed = taskViewModel.completedTasks.length.toDouble();
    final pending = taskViewModel.pendingTasks.length.toDouble();

    return CustomCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          SizedBox(
            height: 200,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: (completed + pending) > 0 ? (completed + pending) : 10,
                barTouchData: BarTouchData(enabled: false),
                titlesData: FlTitlesData(
                  show: true,
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        if (value.toInt() == 0) {
                          return const Text('Hoàn thành');
                        } else if (value.toInt() == 1) {
                          return const Text('Chờ thực hiện');
                        }
                        return const Text('');
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 40,
                      getTitlesWidget: (value, meta) {
                        return Text(
                          value.toInt().toString(),
                          style: const TextStyle(fontSize: 12),
                        );
                      },
                    ),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                ),
                gridData: FlGridData(show: false),
                borderData: FlBorderData(show: false),
                barGroups: [
                  BarChartGroupData(
                    x: 0,
                    barRods: [
                      BarChartRodData(
                        toY: completed,
                        color: AppColors.accentGreen,
                        width: 40,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(8),
                        ),
                      ),
                    ],
                  ),
                  BarChartGroupData(
                    x: 1,
                    barRods: [
                      BarChartRodData(
                        toY: pending,
                        color: AppColors.warning,
                        width: 40,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(8),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmotionChart(EmotionViewModel emotionViewModel) {
    final emotions = emotionViewModel.emotions;
    final emotionCounts = <String, int>{};
    
    for (var emotion in emotions) {
      emotionCounts[emotion.mood] = (emotionCounts[emotion.mood] ?? 0) + 1;
    }

    final colors = [
      AppColors.moodHappy,
      AppColors.moodSad,
      AppColors.moodAngry,
      AppColors.moodExcited,
      AppColors.moodCalm,
    ];

    final moodLabels = {
      'happy': 'Vui vẻ',
      'sad': 'Buồn',
      'angry': 'Tức giận',
      'excited': 'Hào hứng',
      'calm': 'Bình tĩnh',
    };

    final entries = emotionCounts.entries.toList();
    final maxValue = entries.isEmpty ? 1.0 : entries.map((e) => e.value).reduce((a, b) => a > b ? a : b).toDouble();

    return CustomCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          SizedBox(
            height: 200,
            child: entries.isEmpty
                ? const Center(child: Text('Chưa có dữ liệu'))
                : BarChart(
                    BarChartData(
                      alignment: BarChartAlignment.spaceAround,
                      maxY: maxValue > 0 ? maxValue : 10,
                      barTouchData: BarTouchData(enabled: false),
                      titlesData: FlTitlesData(
                        show: true,
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, meta) {
                              if (value.toInt() < entries.length) {
                                return Padding(
                                  padding: const EdgeInsets.only(top: 8),
                                  child: Text(
                                    moodLabels[entries[value.toInt()].key] ?? entries[value.toInt()].key,
                                    style: const TextStyle(fontSize: 10),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                );
                              }
                              return const Text('');
                            },
                          ),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 40,
                            getTitlesWidget: (value, meta) {
                              return Text(
                                value.toInt().toString(),
                                style: const TextStyle(fontSize: 12),
                              );
                            },
                          ),
                        ),
                        topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                      ),
                      gridData: FlGridData(show: false),
                      borderData: FlBorderData(show: false),
                      barGroups: List.generate(
                        entries.length,
                        (index) => BarChartGroupData(
                          x: index,
                          barRods: [
                            BarChartRodData(
                              toY: entries[index].value.toDouble(),
                              color: colors[index % colors.length],
                              width: 30,
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(8),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildSchedulePieChart(ScheduleViewModel scheduleViewModel) {
    final schedules = scheduleViewModel.schedules;
    final typeCounts = <String, int>{};
    
    for (var schedule in schedules) {
      typeCounts[schedule.type] = (typeCounts[schedule.type] ?? 0) + 1;
    }

    final typeColors = {
      'study': AppColors.primaryBlue,
      'play': AppColors.secondaryOrange,
      'sleep': AppColors.accentPurple,
      'meal': AppColors.accentGreen,
      'other': AppColors.textSecondary,
    };

    final typeLabels = {
      'study': 'Học tập',
      'play': 'Vui chơi',
      'sleep': 'Ngủ',
      'meal': 'Ăn uống',
      'other': 'Khác',
    };

    final entries = typeCounts.entries.toList();
    final total = entries.fold<int>(0, (sum, entry) => sum + entry.value);

    return CustomCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          SizedBox(
            height: 200,
            child: entries.isEmpty
                ? const Center(child: Text('Chưa có dữ liệu'))
                : PieChart(
                    PieChartData(
                      sectionsSpace: 2,
                      centerSpaceRadius: 40,
                      sections: entries.map((entry) {
                        final percentage = (entry.value / total) * 100;
                        return PieChartSectionData(
                          value: entry.value.toDouble(),
                          title: '${percentage.toStringAsFixed(0)}%',
                          color: typeColors[entry.key] ?? AppColors.textSecondary,
                          radius: 80,
                          titleStyle: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textWhite,
                          ),
                        );
                      }).toList(),
                    ),
                  ),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 16,
            runSpacing: 8,
            children: entries.map((entry) {
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      color: typeColors[entry.key] ?? AppColors.textSecondary,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${typeLabels[entry.key]}: ${entry.value}',
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
