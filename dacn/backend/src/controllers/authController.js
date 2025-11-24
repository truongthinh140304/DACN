const jwt = require('jsonwebtoken');
const { Parent } = require('../models');

const generateToken = (id) => {
  return jwt.sign({ id }, process.env.JWT_SECRET, {
    expiresIn: process.env.JWT_EXPIRES_IN || '7d'
  });
};

const register = async (req, res) => {
  try {
    const { name, email, password } = req.body;

    if (!name || !email || !password) {
      return res.status(400).json({
        success: false,
        message: 'Please provide name, email, and password'
      });
    }

    // Check if parent already exists
    const existingParent = await Parent.findOne({ where: { email } });
    if (existingParent) {
      return res.status(400).json({
        success: false,
        message: 'Email already registered'
      });
    }

    // Create new parent
    const parent = await Parent.create({
      name,
      email,
      password
    });

    const token = generateToken(parent.id);

    res.status(201).json({
      success: true,
      message: 'Registration successful',
      data: {
        parent: {
          id: parent.id,
          name: parent.name,
          email: parent.email
        },
        token
      }
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Registration failed',
      error: error.message
    });
  }
};

const login = async (req, res) => {
  try {
    const { email, password } = req.body;

    if (!email || !password) {
      return res.status(400).json({
        success: false,
        message: 'Please provide email and password'
      });
    }

    // Find parent by email
    const parent = await Parent.findOne({ where: { email } });
    if (!parent) {
      return res.status(401).json({
        success: false,
        message: 'Invalid email'
      });
    }

    // Check password
    const isPasswordValid = await parent.comparePassword(password);
    if (!isPasswordValid) {
      return res.status(401).json({
        success: false,
        message: 'Invalid password'
      });
    }

    const token = generateToken(parent.id);

    res.json({
      success: true,
      message: 'Login successful',
      data: {
        parent: {
          id: parent.id,
          name: parent.name,
          email: parent.email
        },
        token
      }
    });
  } catch (error) {
    console.error('Login error:', error);
    console.error('Error stack:', error.stack);
    res.status(500).json({
      success: false,
      message: 'Login failed',
      error: process.env.NODE_ENV === 'development' ? error.message : 'Internal server error'
    });
  }
};

// Get current user info (verify token)
// This endpoint requires authMiddleware
const getMe = async (req, res) => {
  try {
    // req.user is set by authMiddleware
    const parent = req.user;

    res.json({
      success: true,
      message: 'Token is valid',
      data: {
        parent: {
          id: parent.id,
          name: parent.name,
          email: parent.email
        }
      }
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Failed to get user info',
      error: process.env.NODE_ENV === 'development' ? error.message : 'Internal server error'
    });
  }
};

module.exports = { register, login, getMe };

