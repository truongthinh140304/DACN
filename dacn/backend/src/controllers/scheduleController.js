const { Schedule, Child, Task } = require('../models');

const createSchedule = async (req, res) => {
  try {
    const { child_id, type, start_time, end_time, date, auto_create_task } = req.body;

    if (!child_id || !type || !start_time || !end_time) {
      return res.status(400).json({
        success: false,
        message: 'Please provide child_id, type, start_time, and end_time'
      });
    }

    // Verify child exists and belongs to parent
    const child = await Child.findByPk(child_id);
    if (!child) {
      return res.status(404).json({
        success: false,
        message: 'Child not found'
      });
    }

    if (child.parent_id !== req.userId) {
      return res.status(403).json({
        success: false,
        message: 'Access denied'
      });
    }

    const schedule = await Schedule.create({
      child_id,
      type,
      start_time,
      end_time,
      date: date || new Date().toISOString().split('T')[0]
    });

    // Tự động tạo task chỉ khi auto_create_task = true (mặc định false - phụ huynh tự tạo)
    if (auto_create_task === true) {
      // Tạo title cho task dựa trên type
      const taskTitles = {
        'study': 'Hoàn thành lịch học tập',
        'play': 'Tham gia hoạt động vui chơi',
        'sleep': 'Đi ngủ đúng giờ',
        'meal': 'Ăn uống đúng giờ',
        'other': 'Hoàn thành lịch trình'
      };
      
      const taskTitle = taskTitles[type] || 'Hoàn thành lịch trình';
      const taskDescription = `${taskTitle} từ ${start_time} đến ${end_time}`;
      
      // Tạo task với reward mặc định (có thể tùy chỉnh)
      const rewards = {
        'study': 10,
        'play': 5,
        'sleep': 5,
        'meal': 5,
        'other': 5
      };
      
      await Task.create({
        child_id,
        title: taskTitle,
        description: taskDescription,
        reward: rewards[type] || 5,
        status: 'pending'
      });
    }

    res.status(201).json({
      success: true,
      message: 'Schedule created successfully',
      data: schedule
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Error creating schedule',
      error: error.message
    });
  }
};

const getSchedulesByChild = async (req, res) => {
  try {
    const childId = req.params.childId;

    // Verify child belongs to parent
    const child = await Child.findByPk(childId);
    if (!child) {
      return res.status(404).json({
        success: false,
        message: 'Child not found'
      });
    }

    if (child.parent_id !== req.userId) {
      return res.status(403).json({
        success: false,
        message: 'Access denied'
      });
    }

    const schedules = await Schedule.findAll({
      where: { child_id: childId },
      order: [['date', 'DESC'], ['start_time', 'ASC']]
    });

    res.json({
      success: true,
      data: schedules
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Error fetching schedules',
      error: error.message
    });
  }
};

module.exports = { createSchedule, getSchedulesByChild };

