const { Task, Child, PointsHistory } = require('../models');

const createTask = async (req, res) => {
  try {
    const { child_id, title, description, reward } = req.body;

    if (!child_id || !title) {
      return res.status(400).json({
        success: false,
        message: 'Please provide child_id and title'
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

    const task = await Task.create({
      child_id,
      title,
      description: description || null,
      reward: reward || 0,
      status: 'pending'
    });

    res.status(201).json({
      success: true,
      message: 'Task created successfully',
      data: task
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Error creating task',
      error: error.message
    });
  }
};

const getTasksByChild = async (req, res) => {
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

    const tasks = await Task.findAll({
      where: { child_id: childId },
      order: [['created_at', 'DESC']]
    });

    res.json({
      success: true,
      data: tasks
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Error fetching tasks',
      error: error.message
    });
  }
};

const completeTask = async (req, res) => {
  try {
    const taskId = req.params.taskId;
    const { password } = req.body;

    // Require password for completing task
    if (!password) {
      return res.status(400).json({
        success: false,
        message: 'Password is required to complete task'
      });
    }

    const task = await Task.findByPk(taskId, {
      include: [{ model: Child, as: 'child' }]
    });

    if (!task) {
      return res.status(404).json({
        success: false,
        message: 'Task not found'
      });
    }

    // Verify child belongs to parent
    if (task.child.parent_id !== req.userId) {
      return res.status(403).json({
        success: false,
        message: 'Access denied'
      });
    }

    // Verify password
    const isPasswordValid = await req.user.comparePassword(password);
    if (!isPasswordValid) {
      return res.status(401).json({
        success: false,
        message: 'Invalid password'
      });
    }

    if (task.status === 'completed') {
      return res.status(400).json({
        success: false,
        message: 'Task already completed'
      });
    }

    task.status = 'completed';
    await task.save();

    // Add points if reward > 0
    if (task.reward > 0) {
      await PointsHistory.create({
        child_id: task.child_id,
        points: task.reward,
        note: `Completed task: ${task.title}`
      });
    }

    res.json({
      success: true,
      message: 'Task completed successfully',
      data: task
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Error completing task',
      error: error.message
    });
  }
};

module.exports = { createTask, getTasksByChild, completeTask };

