const { Child, Parent, Schedule, Task, PointsHistory, Emotion } = require('../models');

const createChild = async (req, res) => {
  try {
    const { name, age } = req.body;
    const parentId = req.userId;

    if (!name || !age) {
      return res.status(400).json({
        success: false,
        message: 'Please provide name and age'
      });
    }

    const child = await Child.create({
      parent_id: parentId,
      name,
      age
    });

    res.status(201).json({
      success: true,
      message: 'Child created successfully',
      data: child
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Error creating child',
      error: error.message
    });
  }
};

const getChildrenByParent = async (req, res) => {
  try {
    const parentId = req.params.parentId || req.userId;

    const children = await Child.findAll({
      where: { parent_id: parentId },
      order: [['createdAt', 'DESC']]
    });

    res.json({
      success: true,
      data: children
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Error fetching children',
      error: error.message
    });
  }
};

const getChildDetail = async (req, res) => {
  try {
    const childId = req.params.id;

    const child = await Child.findByPk(childId, {
      include: [
        {
          model: Parent,
          as: 'parent',
          attributes: ['id', 'name', 'email']
        },
        {
          model: Schedule,
          as: 'schedules',
          order: [['date', 'DESC'], ['start_time', 'ASC']]
        },
        {
          model: Task,
          as: 'tasks',
          order: [['createdAt', 'DESC']]
        },
        {
          model: PointsHistory,
          as: 'pointsHistory',
          order: [['created_at', 'DESC']],
          limit: 10
        },
        {
          model: Emotion,
          as: 'emotions',
          order: [['date', 'DESC']],
          limit: 7
        }
      ]
    });

    if (!child) {
      return res.status(404).json({
        success: false,
        message: 'Child not found'
      });
    }

    // Calculate total points
    const pointsHistory = await PointsHistory.findAll({
      where: { child_id: childId }
    });
    const totalPoints = pointsHistory.reduce((sum, record) => sum + record.points, 0);

    res.json({
      success: true,
      data: {
        ...child.toJSON(),
        totalPoints
      }
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Error fetching child details',
      error: error.message
    });
  }
};

module.exports = { createChild, getChildrenByParent, getChildDetail };

