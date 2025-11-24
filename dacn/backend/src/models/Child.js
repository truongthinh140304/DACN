const { DataTypes } = require('sequelize');
const { sequelize } = require('../config/db');

const Child = sequelize.define('Child', {
  id: {
    type: DataTypes.INTEGER,
    primaryKey: true,
    autoIncrement: true
  },
  parent_id: {
    type: DataTypes.INTEGER,
    allowNull: false,
    references: {
      model: 'parents',
      key: 'id'
    }
  },
  name: {
    type: DataTypes.STRING(100),
    allowNull: false
  },
  age: {
    type: DataTypes.INTEGER,
    allowNull: false,
    validate: {
      min: 0,
      max: 18
    }
  },
  avatar_url: {
    // Base64 chuỗi có thể rất dài nên dùng LONGTEXT thay vì VARCHAR
    type: DataTypes.TEXT('long'),
    allowNull: true,
    defaultValue: null
  }
}, {
  tableName: 'children',
  timestamps: true,
  underscored: true,
  createdAt: 'created_at',
  updatedAt: 'updated_at'
});

module.exports = Child;

