const express = require('express');
const router = express.Router();
const promocionController = require('../controllers/promocionController');

router.post('/', promocionController.crearPromocion);
router.get('/activas', promocionController.obtenerPromocionesActivas);
router.get('/validar/:codigo', promocionController.validarCodigo);

module.exports = router;