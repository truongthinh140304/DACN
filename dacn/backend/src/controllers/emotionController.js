const { Emotion, Child } = require('../models');

const createEmotion = async (req, res) => {
  try {
    const { child_id, mood, note, date } = req.body;

    if (!child_id || !mood) {
      return res.status(400).json({
        success: false,
        message: 'Please provide child_id and mood'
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

    const emotion = await Emotion.create({
      child_id,
      mood,
      note: note || null,
      date: date || new Date().toISOString().split('T')[0]
    });

    res.status(201).json({
      success: true,
      message: 'Emotion recorded successfully',
      data: emotion
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Error creating emotion',
      error: error.message
    });
  }
};

const getEmotionsByChild = async (req, res) => {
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

    const emotions = await Emotion.findAll({
      where: { child_id: childId },
      order: [['date', 'DESC'], ['created_at', 'DESC']]
    });

    res.json({
      success: true,
      data: emotions
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Error fetching emotions',
      error: error.message
    });
  }
};

module.exports = { createEmotion, getEmotionsByChild };

