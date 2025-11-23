const express = require('express');
const router = express.Router();
const authMiddleware = require('../middleware/authMiddleware');
const { createChild, getChildrenByParent, getChildDetail, updateChildAvatar, deleteChild } = require('../controllers/childController');

router.post('/', authMiddleware, createChild);
router.get('/detail/:id', authMiddleware, getChildDetail);
router.put('/:id/avatar', authMiddleware, updateChildAvatar);
router.delete('/:id', authMiddleware, deleteChild);
router.get('/:parentId', authMiddleware, getChildrenByParent);

module.exports = router;

