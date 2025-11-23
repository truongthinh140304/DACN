const { Parent } = require('../models');

const getParent = async (req, res) => {
  try {
    const parent = await Parent.findByPk(req.params.id, {
      attributes: ['id', 'name', 'email', 'created_at']
    });

    if (!parent) {
      return res.status(404).json({
        success: false,
        message: 'Parent not found'
      });
    }

    res.json({
      success: true,
      data: parent
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Error fetching parent',
      error: error.message
    });
  }
};

const updateParent = async (req, res) => {
  try {
    const { name, email, password } = req.body;
    const parent = await Parent.findByPk(req.params.id);

    if (!parent) {
      return res.status(404).json({
        success: false,
        message: 'Parent not found'
      });
    }

    // Check if email is being changed and already exists
    if (email && email !== parent.email) {
      const existingParent = await Parent.findOne({ where: { email } });
      if (existingParent) {
        return res.status(400).json({
          success: false,
          message: 'Email already in use'
        });
      }
    }

    // Update fields
    if (name) parent.name = name;
    if (email) parent.email = email;
    if (password) parent.password = password;

    await parent.save();

    res.json({
      success: true,
      message: 'Parent updated successfully',
      data: {
        id: parent.id,
        name: parent.name,
        email: parent.email
      }
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Error updating parent',
      error: error.message
    });
  }
};

module.exports = { getParent, updateParent };

