import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/schedule_viewmodel.dart';
import '../../viewmodels/child_viewmodel.dart';
import '../../core/constants/app_colors.dart';
import '../../widgets/custom_card.dart';
import '../../widgets/schedule_tile.dart';
import 'package:intl/intl.dart';

class LearningScheduleScreen extends StatelessWidget {
  const LearningScheduleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text(
          'Học theo lịch',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        backgroundColor: AppColors.backgroundWhite,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Consumer2<ScheduleViewModel, ChildViewModel>(
        builder: (context, scheduleViewModel, childViewModel, _) {
          final child = childViewModel.selectedChild;
          if (child == null) {
            return const Center(
              child: Text('Không tìm thấy thông tin trẻ'),
            );
          }

          final todaySchedules = scheduleViewModel.getTodaySchedules();
          
          // Lọc chỉ lấy lịch học tập
          final studySchedules = todaySchedules
              .where((schedule) => schedule.type == 'study')
              .toList();

          if (studySchedules.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: CustomCard(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.school_outlined,
                        size: 80,
                        color: AppColors.textLight,
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'Không có lịch học',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Hôm nay không có lịch học tập nào được lên kế hoạch.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }

          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              gradient: AppColors.primaryGradient,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.school,
                              color: AppColors.textWhite,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Lịch học hôm nay',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  DateFormat('EEEE, dd/MM/yyyy', 'vi').format(DateTime.now()),
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      // Schedule list
                      Text(
                        'Danh sách lịch học (${studySchedules.length})',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final schedule = studySchedules[index];
                    return Padding(
                      padding: EdgeInsets.only(
                        left: 16,
                        right: 16,
                        bottom: index == studySchedules.length - 1 ? 24 : 12,
                      ),
                      child: ScheduleTile(schedule: schedule),
                    );
                  },
                  childCount: studySchedules.length,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

