const express = require('express');
const router = express.Router();
const authMiddleware = require('../middleware/authMiddleware');
const { createEmotion, getEmotionsByChild } = require('../controllers/emotionController');

router.post('/', authMiddleware, createEmotion);
router.get('/:childId', authMiddleware, getEmotionsByChild);

module.exports = router;

