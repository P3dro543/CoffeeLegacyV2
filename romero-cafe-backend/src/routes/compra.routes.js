const express = require('express');
const router = express.Router();
const compraController = require('../controllers/compraController');


router.post('/', compraController.procesarCompra);


router.get('/usuario/:idUsuario', compraController.verComprasUsuario);


router.get('/:idCompra', compraController.verDetalleCompra);   

module.exports = router;