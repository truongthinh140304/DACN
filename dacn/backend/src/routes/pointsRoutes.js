const express = require('express');
const router = express.Router();
const authMiddleware = require('../middleware/authMiddleware');
const { addPoints, getPointsByChild } = require('../controllers/pointsController');

router.post('/', authMiddleware, addPoints);
router.get('/:childId', authMiddleware, getPointsByChild);

module.exports = router;

