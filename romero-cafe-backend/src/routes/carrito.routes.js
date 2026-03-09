const express = require('express');
const router = express.Router();
const carritoController = require('../controllers/carritoController');

 router.post('/', carritoController.agregarAlCarrito);

 router.get('/:idUsuario', carritoController.verCarrito);

 router.put('/detalle/:idDetalle', carritoController.actualizarCantidad);  // ← AGREGAR

 router.delete('/detalle/:idDetalle', carritoController.eliminarDelCarrito); // ← AGREGAR

module.exports = router;