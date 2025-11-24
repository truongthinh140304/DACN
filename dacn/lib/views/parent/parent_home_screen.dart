import 'package:flutter/material.dart';
import '../../core/utils/image_utils.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/child_viewmodel.dart';
import '../../viewmodels/task_viewmodel.dart';
import '../../viewmodels/schedule_viewmodel.dart';
import '../../viewmodels/points_viewmodel.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/storage_service.dart';
import '../../widgets/header_section.dart';
import '../../widgets/custom_card.dart';
import '../../widgets/custom_button.dart';
import '../auth/login_screen.dart';
import 'manage_children_screen.dart';
import 'add_schedule_screen.dart';
import 'add_task_screen.dart';
import 'reports_screen.dart';
import '../child/child_selection_screen.dart';
import 'schedule_calendar_screen.dart';

class ParentHomeScreen extends StatefulWidget {
  const ParentHomeScreen({super.key});

  @override
  State<ParentHomeScreen> createState() => _ParentHomeScreenState();
}

class _ParentHomeScreenState extends State<ParentHomeScreen> {
  final StorageService _storageService = StorageService();
  int _selectedIndex = 0;
  int? _selectedChildIdForStats; // Trẻ được chọn để xem thống kê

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
      
      // Load data for first child if available
      if (childViewModel.children.isNotEmpty) {
        final firstChild = childViewModel.children.first;
        _selectedChildIdForStats = firstChild.id;
        await _loadChildData(firstChild.id);
      }
    }
  }

  Future<void> _loadChildData(int childId) async {
    final taskViewModel = Provider.of<TaskViewModel>(context, listen: false);
    final scheduleViewModel = Provider.of<ScheduleViewModel>(context, listen: false);
    final pointsViewModel = Provider.of<PointsViewModel>(context, listen: false);
    
    await Future.wait([
      taskViewModel.loadTasks(childId),
      scheduleViewModel.loadSchedules(childId),
      pointsViewModel.loadPoints(childId),
    ]);
  }

  Future<void> _showLogoutDialog() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.error.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.logout_rounded,
                color: AppColors.error,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            const Text(
              'Đăng xuất',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        content: const Text(
          'Bạn có chắc chắn muốn đăng xuất?',
          style: TextStyle(fontSize: 16),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(
              'Hủy',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.error,
                  AppColors.error.withOpacity(0.8),
                ],
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text(
                'Đăng xuất',
                style: TextStyle(
                  color: AppColors.textWhite,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );

    if (result == true) {
      await _handleLogout();
    }
  }

  Future<void> _handleLogout() async {
    final authViewModel = Provider.of<AuthViewModel>(context, listen: false);
    await authViewModel.logout();
    if (mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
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
          const ManageChildrenScreen(),
          const ScheduleCalendarScreen(),
          const ReportsScreen(),
        ],
      ),
      bottomNavigationBar: _buildBottomNavBar(),
    );
  }

  Widget _buildBottomNavBar() {
    return Container(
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
            icon: Icon(Icons.people_outline),
            activeIcon: Icon(Icons.people),
            label: 'Quản lý trẻ',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_month_outlined),
            activeIcon: Icon(Icons.calendar_month),
            label: 'Lịch học',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.analytics_outlined),
            activeIcon: Icon(Icons.analytics),
            label: 'Báo cáo',
          ),
        ],
      ),
    );
  }

  Widget _buildDashboard() {
    return Consumer<AuthViewModel>(
      builder: (context, authViewModel, _) {
        final parentName = authViewModel.currentUser?.name ?? 'Phụ huynh';
        
        return CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: HeaderSection(
                name: parentName,
                subtitle: 'Quản lý thời gian và hoạt động của trẻ',
                onLogout: _showLogoutDialog,
              ),
            ),
            SliverToBoxAdapter(
              child: Consumer3<ChildViewModel, TaskViewModel, ScheduleViewModel>(
                builder: (context, childViewModel, taskViewModel, scheduleViewModel, _) {
                  if (childViewModel.isLoading) {
                    return const Padding(
                      padding: EdgeInsets.all(32.0),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }

                  final children = childViewModel.children;
                  final todaySchedules = scheduleViewModel.getTodaySchedules();
                  final completedTasks = taskViewModel.completedTasks;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 20),
                      // Today's Summary
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          'Tóm tắt hôm nay',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Summary Cards
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          children: [
                            _buildSummaryCard(
                              icon: Icons.task_alt,
                              title: 'Nhiệm vụ',
                              value: '${completedTasks.length}/${taskViewModel.tasks.length}',
                              color: AppColors.secondaryOrange,
                              gradient: AppColors.secondaryGradient,
                            ),
                            const SizedBox(width: 12),
                            _buildSummaryCard(
                              icon: Icons.schedule,
                              title: 'Lịch trình',
                              value: '${todaySchedules.length}',
                              color: AppColors.primaryBlue,
                              gradient: AppColors.primaryGradient,
                            ),
                            const SizedBox(width: 12),
                            _buildSummaryCard(
                              icon: Icons.child_care,
                              title: 'Trẻ em',
                              value: '${children.length}',
                              color: AppColors.accentGreen,
                              gradient: const LinearGradient(
                                colors: [AppColors.accentGreen, Color(0xFF73D13D)],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Quick Actions
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          'Thao tác nhanh',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          children: [
                            Expanded(
                              child: _buildActionCard(
                                icon: Icons.schedule_rounded,
                                title: 'Thêm lịch',
                                color: AppColors.primaryBlue,
                                onTap: () {
                                  if (children.isEmpty) {
                                    _showSnackBar('Vui lòng thêm trẻ trước');
                                    return;
                                  }
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => const AddScheduleScreen(),
                                    ),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildActionCard(
                                icon: Icons.task_rounded,
                                title: 'Thêm nhiệm vụ',
                                color: AppColors.secondaryOrange,
                                onTap: () {
                                  if (children.isEmpty) {
                                    _showSnackBar('Vui lòng thêm trẻ trước');
                                    return;
                                  }
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => const AddTaskScreen(),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          children: [
                            Expanded(
                              child: _buildActionCard(
                                icon: Icons.analytics_rounded,
                                title: 'Xem báo cáo',
                                color: AppColors.accentPink,
                                onTap: () {
                                  setState(() => _selectedIndex = 3);
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildActionCard(
                                icon: Icons.child_care_rounded,
                                title: 'Chế độ trẻ',
                                color: AppColors.accentPurple,
                                onTap: () {
                                  if (children.isEmpty) {
                                    _showSnackBar('Vui lòng thêm trẻ trước');
                                    return;
                                  }
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => const ChildSelectionScreen(),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Chart Section
                      if (children.isNotEmpty) ...[
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Thống kê nhiệm vụ',
                                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              _buildChildSelector(children, childViewModel),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildTaskChart(taskViewModel),
                        const SizedBox(height: 24),
                      ],
                      // Children List
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Danh sách trẻ',
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            TextButton.icon(
                              onPressed: () => setState(() => _selectedIndex = 1),
                              icon: const Icon(Icons.add_circle_outline),
                              label: const Text('Thêm'),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (children.isEmpty)
                        CustomCard(
                          child: Column(
                            children: [
                              Icon(
                                Icons.child_care,
                                size: 64,
                                color: AppColors.textLight,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'Chưa có trẻ nào',
                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 8),
                              CustomButton(
                                text: 'Thêm trẻ ngay',
                                onPressed: () {
                                  setState(() => _selectedIndex = 1);
                                },
                                icon: Icons.add,
                                width: 200,
                              ),
                            ],
                          ),
                        )
                      else
                        ...children.map((child) => _buildChildCard(child, childViewModel)),
                      const SizedBox(height: 24),
                    ],
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSummaryCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
    required Gradient gradient,
  }) {
    return Container(
      width: 140,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.textWhite, size: 32),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: AppColors.textWhite,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              color: AppColors.textWhite.withOpacity(0.9),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionCard({
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
  }) {
    return CustomCard(
      onTap: onTap,
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, size: 32, color: color),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildChildSelector(List children, ChildViewModel childViewModel) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.primaryBlue.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.primaryBlue.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: DropdownButton<int>(
        value: _selectedChildIdForStats,
        isDense: true,
        underline: const SizedBox.shrink(),
        icon: Icon(
          Icons.arrow_drop_down,
          color: AppColors.primaryBlue,
          size: 20,
        ),
        style: TextStyle(
          color: AppColors.primaryBlue,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
        items: children.map<DropdownMenuItem<int>>((child) {
          return DropdownMenuItem<int>(
            value: child.id,
            child: Text(
              child.name,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          );
        }).toList(),
        onChanged: (int? newChildId) async {
          if (newChildId != null && newChildId != _selectedChildIdForStats) {
            setState(() {
              _selectedChildIdForStats = newChildId;
            });
            await _loadChildData(newChildId);
          }
        },
      ),
    );
  }

  Widget _buildTaskChart(TaskViewModel taskViewModel) {
    // TaskViewModel đã load tasks theo childId rồi, nên không cần lọc lại
    // Nhưng để chắc chắn, vẫn lọc theo childId được chọn
    final childTasks = _selectedChildIdForStats != null
        ? taskViewModel.tasks
            .where((task) => task.childId == _selectedChildIdForStats)
            .toList()
        : taskViewModel.tasks;
    
    final completed = childTasks
        .where((task) => task.status == 'completed' || task.status == 'approved')
        .length
        .toDouble();
    final pending = childTasks
        .where((task) => task.status == 'pending')
        .length
        .toDouble();
    final total = childTasks.length.toDouble();
    
    if (childTasks.isEmpty) {
      return CustomCard(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            Icon(
              Icons.bar_chart_outlined,
              size: 64,
              color: AppColors.textLight,
            ),
            const SizedBox(height: 16),
            Text(
              'Chưa có nhiệm vụ nào',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 16,
              ),
            ),
            if (_selectedChildIdForStats != null) ...[
              const SizedBox(height: 8),
              Text(
                'Hãy thêm nhiệm vụ cho trẻ này',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                ),
              ),
            ],
          ],
        ),
      );
    }

    return CustomCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 200,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: total > 0 ? total : 10,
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

  Widget _buildChildCard(child, ChildViewModel childViewModel) {
    return CustomCard(
      onTap: () {
        childViewModel.selectChild(child);
        setState(() => _selectedIndex = 1);
      },
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              gradient: child.avatarUrl == null
                  ? AppColors.primaryGradient
                  : null,
              borderRadius: BorderRadius.circular(16),
              border: child.avatarUrl != null
                  ? Border.all(
                      color: AppColors.primaryBlue.withOpacity(0.2),
                      width: 2,
                    )
                  : null,
            ),
            child: child.avatarUrl != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: child.avatarUrl!.startsWith('data:')
                        ? _buildBase64Image(child.avatarUrl!, child.name)
                        : Image.network(
                            child.avatarUrl!,
                            width: 56,
                            height: 56,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Center(
                                child: Text(
                                  child.name[0].toUpperCase(),
                                  style: const TextStyle(
                                    color: AppColors.textWhite,
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              );
                            },
                          ),
                  )
                : Center(
                    child: Text(
                      child.name[0].toUpperCase(),
                      style: const TextStyle(
                        color: AppColors.textWhite,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  child.name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${child.age} tuổi',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
                if (child.totalPoints != null) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(
                        Icons.star,
                        size: 16,
                        color: AppColors.accentYellow,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${child.totalPoints} điểm',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.accentYellow,
                        ),
                      ),
                    ],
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
  }

  Widget _buildBase64Image(String dataUrl, String childName) {
    final bytes = ImageUtils.safeDecodeDataUrl(dataUrl);
    if (bytes != null) {
      return Image.memory(
        bytes,
        width: 56,
        height: 56,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Center(
            child: Text(
              childName.isNotEmpty ? childName[0].toUpperCase() : '?',
              style: const TextStyle(
                color: AppColors.textWhite,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          );
        },
      );
    } else {
      // If decoding fails, show fallback
      return Center(
        child: Text(
          childName.isNotEmpty ? childName[0].toUpperCase() : '?',
          style: const TextStyle(
            color: AppColors.textWhite,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }
}
