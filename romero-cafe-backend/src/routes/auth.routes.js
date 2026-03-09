const express = require('express');
const router = express.Router();
const authController = require('../controllers/authcontroller');

router.post('/register', authController.register);
router.post('/login', authController.login);
router.get('/profile/:idUsuario', authController.getProfile);        
router.put('/profile/:idUsuario', authController.updateProfile);   

module.exports = router;