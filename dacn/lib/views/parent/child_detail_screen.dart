import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/child_viewmodel.dart';
import '../../viewmodels/schedule_viewmodel.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/image_utils.dart';
import '../../widgets/custom_card.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/schedule_tile.dart';
import '../../widgets/page_container.dart';
import 'schedule_calendar_screen.dart';
import '../child/child_home_screen.dart';
import 'package:intl/intl.dart';

class ChildDetailScreen extends StatefulWidget {
  final int childId;

  const ChildDetailScreen({
    super.key,
    required this.childId,
  });

  @override
  State<ChildDetailScreen> createState() => _ChildDetailScreenState();
}

class _ChildDetailScreenState extends State<ChildDetailScreen> {
  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final childViewModel = Provider.of<ChildViewModel>(context, listen: false);
    final scheduleViewModel = Provider.of<ScheduleViewModel>(context, listen: false);
    
    await Future.wait([
      childViewModel.loadChildDetail(widget.childId),
      scheduleViewModel.loadSchedules(widget.childId),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return PageContainer(
      title: 'Thông tin trẻ',
      backgroundColor: AppColors.backgroundLight,
      child: Consumer2<ChildViewModel, ScheduleViewModel>(
        builder: (context, childViewModel, scheduleViewModel, _) {
          if (childViewModel.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final child = childViewModel.selectedChild;
          if (child == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 64,
                    color: AppColors.error,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Không tìm thấy thông tin trẻ',
                    style: TextStyle(
                      fontSize: 16,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 24),
                  CustomButton(
                    text: 'Quay lại',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icons.arrow_back,
                  ),
                ],
              ),
            );
          }

          final schedules = scheduleViewModel.schedules;
          final todaySchedules = scheduleViewModel.getTodaySchedules();

          return RefreshIndicator(
            onRefresh: _loadData,
            color: AppColors.primaryBlue,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Avatar and Info Card with gradient background
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppColors.primaryBlue.withOpacity(0.1),
                          AppColors.secondaryOrange.withOpacity(0.1),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: AppColors.primaryBlue.withOpacity(0.2),
                        width: 1,
                      ),
                    ),
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      children: [
                        // Avatar with enhanced shadow
                        Container(
                          width: 140,
                          height: 140,
                          decoration: BoxDecoration(
                            gradient: child.avatarUrl == null
                                ? AppColors.primaryGradient
                                : null,
                            color: child.avatarUrl != null
                                ? AppColors.backgroundWhite
                                : null,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primaryBlue.withOpacity(0.4),
                                blurRadius: 30,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: child.avatarUrl != null
                              ? ClipOval(
                                  child: _buildAvatarImage(
                                    child.avatarUrl,
                                    child.name,
                                  ),
                                )
                              : _buildAvatarFallback(child.name),
                        ),
                        const SizedBox(height: 28),
                        // Name
                        Text(
                          child.name,
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 12),
                        // Age with icon
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.backgroundWhite,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: AppColors.primaryBlue.withOpacity(0.2),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.cake_rounded,
                                size: 20,
                                color: AppColors.secondaryOrange,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '${child.age} tuổi',
                                style: TextStyle(
                                  fontSize: 18,
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (child.totalPoints != null) ...[
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  AppColors.accentYellow.withOpacity(0.3),
                                  AppColors.accentYellow.withOpacity(0.2),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: AppColors.accentYellow.withOpacity(0.4),
                                width: 1.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.accentYellow.withOpacity(0.2),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.star_rounded,
                                  size: 24,
                                  color: AppColors.secondaryOrangeDark,
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  '${child.totalPoints} điểm',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.secondaryOrangeDark,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Today's Schedule Section with header card
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppColors.primaryBlue.withOpacity(0.08),
                          AppColors.secondaryOrange.withOpacity(0.08),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppColors.primaryBlue.withOpacity(0.15),
                        width: 1,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                gradient: AppColors.primaryGradient,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.today_rounded,
                                color: AppColors.textWhite,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Text(
                              'Lịch học hôm nay',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        if (todaySchedules.isEmpty)
                          Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: AppColors.backgroundWhite,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.calendar_today_outlined,
                                  size: 56,
                                  color: AppColors.textLight.withOpacity(0.5),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'Chưa có lịch học hôm nay',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: AppColors.textSecondary,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          )
                        else
                          ...todaySchedules.map((schedule) => Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: ScheduleTile(
                                  schedule: schedule,
                                ),
                              )),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  // All Schedules Section with header card
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppColors.secondaryOrange.withOpacity(0.08),
                          AppColors.primaryBlue.withOpacity(0.08),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppColors.secondaryOrange.withOpacity(0.15),
                        width: 1,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                gradient: AppColors.secondaryGradient,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.event_note_rounded,
                                color: AppColors.textWhite,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Text(
                              'Tất cả lịch học',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        // Calendar button
                        CustomCard(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const ScheduleCalendarScreen(
                                  initialChildId: null,
                                ),
                              ),
                            ).then((_) {
                              // Reload data when coming back
                              _loadData();
                            });
                          },
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  gradient: AppColors.primaryGradient,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(
                                  Icons.calendar_month,
                                  color: AppColors.textWhite,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 12),
                              const Expanded(
                                child: Text(
                                  'Xem lịch học theo lịch',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                              const Icon(
                                Icons.arrow_forward_ios,
                                size: 16,
                                color: AppColors.textSecondary,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        if (schedules.isNotEmpty)
                          ...schedules.map((schedule) {
                            final scheduleDate = DateTime.parse(schedule.date);
                            final today = DateTime.now();
                            final isToday = scheduleDate.year == today.year &&
                                scheduleDate.month == today.month &&
                                scheduleDate.day == today.day;
                            final isPast = scheduleDate.isBefore(today) &&
                                !isToday;

                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: CustomCard(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          width: 4,
                                          height: 40,
                                          decoration: BoxDecoration(
                                            gradient: isPast
                                                ? null
                                                : AppColors.primaryGradient,
                                            color: isPast
                                                ? AppColors.textLight
                                                : null,
                                            borderRadius: BorderRadius.circular(2),
                                          ),
                                        ),
                                        const SizedBox(width: 16),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                schedule.typeDisplayName,
                                                style: TextStyle(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.w600,
                                                  color: isPast
                                                      ? AppColors.textLight
                                                      : AppColors.textPrimary,
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Row(
                                                children: [
                                                  Icon(
                                                    Icons.calendar_today,
                                                    size: 14,
                                                    color: AppColors.textSecondary,
                                                  ),
                                                  const SizedBox(width: 4),
                                                  Flexible(
                                                    child: Text(
                                                      DateFormat('dd/MM/yyyy', 'vi')
                                                          .format(scheduleDate),
                                                      style: TextStyle(
                                                        fontSize: 14,
                                                        color: AppColors.textSecondary,
                                                      ),
                                                      overflow: TextOverflow.ellipsis,
                                                    ),
                                                  ),
                                                  const SizedBox(width: 12),
                                                  Icon(
                                                    Icons.access_time,
                                                    size: 14,
                                                    color: AppColors.textSecondary,
                                                  ),
                                                  const SizedBox(width: 4),
                                                  Flexible(
                                                    child: Text(
                                                      '${schedule.startTime} - ${schedule.endTime}',
                                                      style: TextStyle(
                                                        fontSize: 14,
                                                        color: AppColors.textSecondary,
                                                      ),
                                                      overflow: TextOverflow.ellipsis,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildAvatarImage(String? avatarUrl, String childName) {
    if (avatarUrl == null || avatarUrl.isEmpty) {
      return _buildAvatarFallback(childName);
    }

    if (avatarUrl.startsWith('data:')) {
      final bytes = ImageUtils.safeDecodeDataUrl(avatarUrl);
      if (bytes != null && bytes.isNotEmpty) {
        return Image.memory(
          bytes,
          key: ValueKey(avatarUrl.hashCode),
          width: 140,
          height: 140,
          fit: BoxFit.cover,
          cacheWidth: 140,
          cacheHeight: 140,
          errorBuilder: (context, error, stackTrace) =>
              _buildAvatarFallback(childName),
        );
      }
      return _buildAvatarFallback(childName);
    }

    return Image.network(
      avatarUrl,
      width: 140,
      height: 140,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) =>
          _buildAvatarFallback(childName),
    );
  }

  Widget _buildAvatarFallback(String childName) {
    final fallbackLetter =
        childName.isNotEmpty ? childName[0].toUpperCase() : '?';
    return Center(
      child: Text(
        fallbackLetter,
        style: const TextStyle(
          color: AppColors.textWhite,
          fontSize: 56,
          fontWeight: FontWeight.bold,
          letterSpacing: 2,
        ),
      ),
    );
  }
}

