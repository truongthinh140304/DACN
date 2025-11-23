const Parent = require('./Parent');
const Child = require('./Child');
const Schedule = require('./Schedule');
const Task = require('./Task');
const PointsHistory = require('./PointsHistory');
const Emotion = require('./Emotion');

// Define associations
Parent.hasMany(Child, { foreignKey: 'parent_id', as: 'children' });
Child.belongsTo(Parent, { foreignKey: 'parent_id', as: 'parent' });

Child.hasMany(Schedule, { foreignKey: 'child_id', as: 'schedules' });
Schedule.belongsTo(Child, { foreignKey: 'child_id', as: 'child' });

Child.hasMany(Task, { foreignKey: 'child_id', as: 'tasks' });
Task.belongsTo(Child, { foreignKey: 'child_id', as: 'child' });

Child.hasMany(PointsHistory, { foreignKey: 'child_id', as: 'pointsHistory' });
PointsHistory.belongsTo(Child, { foreignKey: 'child_id', as: 'child' });

Child.hasMany(Emotion, { foreignKey: 'child_id', as: 'emotions' });
Emotion.belongsTo(Child, { foreignKey: 'child_id', as: 'child' });

module.exports = {
  Parent,
  Child,
  Schedule,
  Task,
  PointsHistory,
  Emotion
};

