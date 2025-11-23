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
      order: [['created_at', 'DESC']]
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
          order: [['created_at', 'DESC']]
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

const updateChildAvatar = async (req, res) => {
  try {
    const childId = req.params.id;
    const parentId = req.userId;
    const { avatar_url } = req.body;

    const child = await Child.findByPk(childId);

    if (!child) {
      return res.status(404).json({
        success: false,
        message: 'Child not found'
      });
    }

    // Verify that the child belongs to the authenticated parent
    if (child.parent_id !== parentId) {
      return res.status(403).json({
        success: false,
        message: 'You do not have permission to update this child'
      });
    }

    // Update avatar - handle empty string as null
    child.avatar_url = (avatar_url && avatar_url.trim() !== '') ? avatar_url : null;
    await child.save();

    res.json({
      success: true,
      message: 'Avatar updated successfully',
      data: child
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Error updating avatar',
      error: error.message
    });
  }
};

const deleteChild = async (req, res) => {
  try {
    const childId = req.params.id;
    const parentId = req.userId;

    const child = await Child.findByPk(childId);

    if (!child) {
      return res.status(404).json({
        success: false,
        message: 'Child not found'
      });
    }

    // Verify that the child belongs to the authenticated parent
    if (child.parent_id !== parentId) {
      return res.status(403).json({
        success: false,
        message: 'You do not have permission to delete this child'
      });
    }

    // Delete related records (cascade delete should handle this, but being explicit)
    await Schedule.destroy({ where: { child_id: childId } });
    await Task.destroy({ where: { child_id: childId } });
    await PointsHistory.destroy({ where: { child_id: childId } });
    await Emotion.destroy({ where: { child_id: childId } });

    // Delete the child
    await child.destroy();

    res.json({
      success: true,
      message: 'Child deleted successfully'
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Error deleting child',
      error: error.message
    });
  }
};

module.exports = { createChild, getChildrenByParent, getChildDetail, updateChildAvatar, deleteChild };

