require('dotenv').config();
const express = require('express');
const cors = require('cors');

const authRoutes = require('./src/routes/auth.routes');
const carritoRoutes = require('./src/routes/carrito.routes');
const compraRoutes = require('./src/routes/compra.routes');
const productoRoutes = require('./src/routes/producto.routes');
const origenRoutes = require('./src/routes/origen.routes');
const proyectoRoutes = require('./src/routes/proyecto.routes');  
const promocionesRoutes = require('./src/routes/promocion.routes');


const app = express();

app.use(cors());
app.use(express.json());

 app.use((req, res, next) => {
    console.log(`${req.method} ${req.path}`);
    next();
});

app.use('/api/auth', authRoutes);
app.use('/api/carrito', carritoRoutes);
app.use('/api/compra', compraRoutes);
app.use('/api/producto', productoRoutes);
app.use('/api/origen', origenRoutes);
app.use('/api/proyectos', proyectoRoutes);   
app.use('/api/promociones', promocionesRoutes);

app.get('/', (req, res) => {
    res.json({ 
        message: 'API Romero Café funcionando',
        rutas: [
            '/api/auth/register',
            '/api/auth/login',
            '/api/producto',
            '/api/carrito',
            '/api/compra',
            '/api/proyectos'   
        ]
    });
});

module.exports = app;