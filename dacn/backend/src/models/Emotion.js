const { DataTypes } = require('sequelize');
const { sequelize } = require('../config/db');

const Emotion = sequelize.define('Emotion', {
  id: {
    type: DataTypes.INTEGER,
    primaryKey: true,
    autoIncrement: true
  },
  child_id: {
    type: DataTypes.INTEGER,
    allowNull: false,
    references: {
      model: 'children',
      key: 'id'
    }
  },
  mood: {
    type: DataTypes.ENUM('happy', 'sad', 'angry', 'excited', 'calm', 'tired', 'anxious'),
    allowNull: false
  },
  date: {
    type: DataTypes.DATEONLY,
    allowNull: false,
    defaultValue: DataTypes.NOW
  },
  note: {
    type: DataTypes.TEXT,
    allowNull: true
  }
}, {
  tableName: 'emotions',
  timestamps: true,
  underscored: true,
  createdAt: 'created_at',
  updatedAt: 'updated_at'
});

module.exports = Emotion;

