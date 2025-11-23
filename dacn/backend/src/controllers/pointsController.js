const { PointsHistory, Child } = require('../models');

const addPoints = async (req, res) => {
  try {
    const { child_id, points, note } = req.body;

    if (!child_id || points === undefined) {
      return res.status(400).json({
        success: false,
        message: 'Please provide child_id and points'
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

    const pointsHistory = await PointsHistory.create({
      child_id,
      points,
      note: note || 'Manual points adjustment'
    });

    res.status(201).json({
      success: true,
      message: 'Points added successfully',
      data: pointsHistory
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Error adding points',
      error: error.message
    });
  }
};

const getPointsByChild = async (req, res) => {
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

    const pointsHistory = await PointsHistory.findAll({
      where: { child_id: childId },
      order: [['created_at', 'DESC']]
    });

    // Calculate total points
    const totalPoints = pointsHistory.reduce((sum, record) => sum + record.points, 0);

    res.json({
      success: true,
      data: {
        history: pointsHistory,
        totalPoints
      }
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Error fetching points',
      error: error.message
    });
  }
};

module.exports = { addPoints, getPointsByChild };

