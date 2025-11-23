const express = require('express');
const router = express.Router();
const authMiddleware = require('../middleware/authMiddleware');
const { createChild, getChildrenByParent, getChildDetail } = require('../controllers/childController');

router.post('/', authMiddleware, createChild);
router.get('/:parentId', authMiddleware, getChildrenByParent);
router.get('/detail/:id', authMiddleware, getChildDetail);

module.exports = router;

