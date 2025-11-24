const express = require('express');
const cors = require('cors');
require('dotenv').config();
const { connectDB } = require('./config/db');
const { sequelize } = require('./config/db');

// Import routes
const authRoutes = require('./routes/authRoutes');
const parentRoutes = require('./routes/parentRoutes');
const childRoutes = require('./routes/childRoutes');
const scheduleRoutes = require('./routes/scheduleRoutes');
const taskRoutes = require('./routes/taskRoutes');
const pointsRoutes = require('./routes/pointsRoutes');
const emotionRoutes = require('./routes/emotionRoutes');

const app = express();
const PORT = process.env.PORT || 3000;

// Middleware
app.use(cors());
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// Routes
app.use('/api/auth', authRoutes);
app.use('/api/parents', parentRoutes);
app.use('/api/children', childRoutes);
app.use('/api/schedules', scheduleRoutes);
app.use('/api/tasks', taskRoutes);
app.use('/api/points', pointsRoutes);
app.use('/api/emotions', emotionRoutes);

// Health check
app.get('/api/health', (req, res) => {
  res.json({
    success: true,
    message: 'KidTime API is running',
    timestamp: new Date().toISOString()
  });
});

// Error handling middleware
app.use((err, req, res, next) => {
  console.error(err.stack);
  res.status(500).json({
    success: false,
    message: 'Something went wrong!',
    error: process.env.NODE_ENV === 'development' ? err.message : undefined
  });
});

// 404 handler
app.use((req, res) => {
  res.status(404).json({
    success: false,
    message: 'Route not found'
  });
});

// Start server
const startServer = async () => {
  try {
    await connectDB();
    
    // Sync database (force: false in production)
    await sequelize.sync({ alter: false });
    console.log('✅ Database synced successfully.');

    app.listen(PORT, '0.0.0.0', () => {
      console.log(`🚀 Server is running on http://localhost:${PORT}`);
      console.log(`🌐 Server is accessible from network at http://<your-ip>:${PORT}`);
      console.log(`📚 API Documentation:`);
      console.log(`   - Health: GET /api/health`);
      console.log(`   - Auth: POST /api/auth/register, POST /api/auth/login`);
      console.log(`   - Parents: GET /api/parents/:id, PUT /api/parents/:id`);
      console.log(`   - Children: POST /api/children, GET /api/children/:parentId`);
      console.log(`   - Schedules: POST /api/schedules, GET /api/schedules/:childId`);
      console.log(`   - Tasks: POST /api/tasks, GET /api/tasks/:childId, PUT /api/tasks/:taskId/complete`);
      console.log(`   - Points: POST /api/points, GET /api/points/:childId`);
      console.log(`   - Emotions: POST /api/emotions, GET /api/emotions/:childId`);
    });
  } catch (error) {
    console.error('❌ Failed to start server:', error);
    process.exit(1);
  }
};

startServer();

module.exports = app;

