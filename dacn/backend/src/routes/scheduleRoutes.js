const express = require('express');
const router = express.Router();
const authMiddleware = require('../middleware/authMiddleware');
const { createSchedule, getSchedulesByChild } = require('../controllers/scheduleController');

router.post('/', authMiddleware, createSchedule);
router.get('/:childId', authMiddleware, getSchedulesByChild);

module.exports = router;

