const express = require('express');
const router = express.Router();
const authMiddleware = require('../middleware/authMiddleware');
const { getParent, updateParent } = require('../controllers/parentController');

router.get('/:id', authMiddleware, getParent);
router.put('/:id', authMiddleware, updateParent);

module.exports = router;

