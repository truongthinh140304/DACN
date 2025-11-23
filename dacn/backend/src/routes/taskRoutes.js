const express = require('express');
const router = express.Router();
const authMiddleware = require('../middleware/authMiddleware');
const { createTask, getTasksByChild, completeTask } = require('../controllers/taskController');

router.post('/', authMiddleware, createTask);
router.get('/:childId', authMiddleware, getTasksByChild);
router.put('/:taskId/complete', authMiddleware, completeTask);

module.exports = router;

