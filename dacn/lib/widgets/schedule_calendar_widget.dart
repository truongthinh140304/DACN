import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import '../models/schedule.dart';
import '../models/task.dart';
import '../models/child.dart';
import '../core/utils/child_color_helper.dart';
import '../core/constants/app_colors.dart';
import '../core/utils/date_utils.dart';

class ScheduleCalendarWidget extends StatefulWidget {
  final List<Schedule> schedules;
  final List<Task> tasks;
  final List<Child> children;
  final Function(DateTime selectedDate) onDateSelected;

  const ScheduleCalendarWidget({
    super.key,
    required this.schedules,
    required this.tasks,
    required this.children,
    required this.onDateSelected,
  });

  @override
  State<ScheduleCalendarWidget> createState() => _ScheduleCalendarWidgetState();
}

class _ScheduleCalendarWidgetState extends State<ScheduleCalendarWidget> {
  late DateTime _focusedDay;
  late DateTime _selectedDay;
  CalendarFormat _calendarFormat = CalendarFormat.month;

  @override
  void initState() {
    super.initState();
    _focusedDay = DateTime.now();
    _selectedDay = DateTime.now();
    // Delay callback để tránh setState() during build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.onDateSelected(_selectedDay);
    });
  }

  // Lấy các ngày có schedule hoặc task
  Set<DateTime> _getEventDays() {
    final Set<DateTime> eventDays = {};
    
    // Thêm các ngày có schedule
    for (var schedule in widget.schedules) {
      try {
        final normalized = DateUtilsHelper.normalizeDateString(schedule.date);
        final date = DateTime.parse(normalized);
        eventDays.add(DateTime(date.year, date.month, date.day));
      } catch (e) {
        // Ignore invalid dates
      }
    }
    
    // Thêm các ngày có task (dựa trên created_at)
    for (var task in widget.tasks) {
      if (task.createdAt != null) {
        final date = task.createdAt!;
        eventDays.add(DateTime(date.year, date.month, date.day));
      }
    }
    
    return eventDays;
  }

  // Lấy màu dots cho một ngày (có thể có nhiều trẻ)
  List<Color> _getDotColorsForDay(DateTime day) {
    final List<Color> colors = [];
    
    // Tìm schedules của ngày này
    final daySchedules = widget.schedules
        .where((s) => DateUtilsHelper.isSameDay(s.date, day))
        .toList();
    for (var schedule in daySchedules) {
      try {
        final child = widget.children.firstWhere(
          (c) => c.id == schedule.childId,
        );
        final color = ChildColorHelper.getColorForChild(child.id);
        if (!colors.contains(color)) {
          colors.add(color);
        }
      } catch (e) {
        // Child not found, skip
      }
    }
    
    // Tìm tasks của ngày này (dựa trên created_at)
    final dayTasks = widget.tasks.where((task) {
      if (task.createdAt == null) return false;
      final taskDate = task.createdAt!;
      return taskDate.year == day.year &&
          taskDate.month == day.month &&
          taskDate.day == day.day;
    }).toList();
    
    for (var task in dayTasks) {
      try {
        Color color;
        // Sử dụng màu từ task nếu có, nếu không thì dùng màu của child
        if (task.colorHex != null && task.colorHex!.isNotEmpty) {
          try {
            color = Color(int.parse(task.colorHex!.replaceFirst('#', '0xFF')));
          } catch (e) {
            // Nếu parse lỗi, dùng màu của child
            final child = widget.children.firstWhere(
              (c) => c.id == task.childId,
            );
            color = ChildColorHelper.getColorForChild(child.id);
          }
        } else {
          final child = widget.children.firstWhere(
            (c) => c.id == task.childId,
          );
          color = ChildColorHelper.getColorForChild(child.id);
        }
        if (!colors.contains(color)) {
          colors.add(color);
        }
      } catch (e) {
        // Child not found, skip
      }
    }
    
    return colors;
  }

  bool isSameDay(DateTime? a, DateTime? b) {
    if (a == null || b == null) {
      return false;
    }
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  @override
  Widget build(BuildContext context) {
    final eventDays = _getEventDays();
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.backgroundWhite,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TableCalendar(
        firstDay: DateTime.utc(2020, 1, 1),
        lastDay: DateTime.utc(2030, 12, 31),
        focusedDay: _focusedDay,
        selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
        calendarFormat: _calendarFormat,
        eventLoader: (day) {
          return eventDays.contains(DateTime(day.year, day.month, day.day))
              ? [1] // Return non-empty list to mark as event day
              : [];
        },
        startingDayOfWeek: StartingDayOfWeek.monday,
        calendarStyle: CalendarStyle(
          outsideDaysVisible: false,
          weekendTextStyle: const TextStyle(color: AppColors.textSecondary),
          selectedDecoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
            shape: BoxShape.circle,
          ),
          todayDecoration: BoxDecoration(
            color: AppColors.primaryBlue.withOpacity(0.3),
            shape: BoxShape.circle,
            border: Border.all(
              color: AppColors.primaryBlue,
              width: 2,
            ),
          ),
          markerDecoration: const BoxDecoration(
            shape: BoxShape.circle,
          ),
          markersMaxCount: 3,
          markerSize: 6,
          markerMargin: const EdgeInsets.symmetric(horizontal: 1),
        ),
        headerStyle: HeaderStyle(
          formatButtonVisible: true,
          formatButtonShowsNext: false,
          formatButtonDecoration: BoxDecoration(
            color: AppColors.primaryBlue.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          formatButtonTextStyle: const TextStyle(
            color: AppColors.primaryBlue,
            fontWeight: FontWeight.bold,
          ),
          leftChevronIcon: const Icon(
            Icons.chevron_left,
            color: AppColors.primaryBlue,
          ),
          rightChevronIcon: const Icon(
            Icons.chevron_right,
            color: AppColors.primaryBlue,
          ),
        ),
        onDaySelected: (selectedDay, focusedDay) {
          setState(() {
            _selectedDay = selectedDay;
            _focusedDay = focusedDay;
          });
          widget.onDateSelected(selectedDay);
        },
        onFormatChanged: (format) {
          setState(() {
            _calendarFormat = format;
          });
        },
        onPageChanged: (focusedDay) {
          setState(() {
            _focusedDay = focusedDay;
          });
        },
        calendarBuilders: CalendarBuilders(
          markerBuilder: (context, date, events) {
            if (events.isEmpty) return const SizedBox.shrink();
            
            final dotColors = _getDotColorsForDay(date);
            if (dotColors.isEmpty) return const SizedBox.shrink();
            
            return Positioned(
              bottom: 1,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: dotColors.take(3).map((color) {
                  return Container(
                    width: 6,
                    height: 6,
                    margin: const EdgeInsets.symmetric(horizontal: 1),
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                    ),
                  );
                }).toList(),
              ),
            );
          },
        ),
      ),
    );
  }
}

