const db = require('../config/db');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
require('dotenv').config();

exports.register = async (req, res) => {
    try {
        const { nombre, correo, password } = req.body;

        if (!nombre || !correo || !password) {
            return res.status(400).json({ message: "Todos los campos son obligatorios" });
        }

        const passwordHash = await bcrypt.hash(password, 10);

        const sql = `
            INSERT INTO Usuario (nombre, correo, passwordHash)
            VALUES (?, ?, ?)
        `;

        await db.query(sql, [nombre, correo, passwordHash]);

        res.status(201).json({ message: "Usuario registrado correctamente" });

    } catch (error) {

        if (error.code === 'ER_DUP_ENTRY') {
            return res.status(400).json({ message: "El correo ya está registrado" });
        }

        console.error(error);

        res.status(500).json({ message: "Error del servidor" });
    }
};

 exports.getProfile = async (req, res) => {
    try {
        const { idUsuario } = req.params;

        const sql = "SELECT idUsuario, nombre, correo, telefono, direccion, fechaRegistro FROM Usuario WHERE idUsuario = ?";
        const [results] = await db.query(sql, [idUsuario]);

        if (results.length === 0) {
            return res.status(404).json({ message: "Usuario no encontrado" });
        }

        res.json(results[0]);
    } catch (error) {
        console.error(error);
        res.status(500).json({ message: "Error del servidor" });
    }
};

 exports.updateProfile = async (req, res) => {
    try {
        const { idUsuario } = req.params;
        const { nombre, telefono, direccion } = req.body;

        console.log('📝 Actualizando perfil:', { idUsuario, nombre, telefono, direccion });

        const sql = `
            UPDATE Usuario 
            SET nombre = ?, telefono = ?, direccion = ?
            WHERE idUsuario = ?
        `;

        const [result] = await db.query(sql, [nombre, telefono, direccion, idUsuario]);

        if (result.affectedRows === 0) {
            return res.status(404).json({ message: "Usuario no encontrado" });
        }

        console.log('✅ Perfil actualizado');
        res.json({ message: "Perfil actualizado correctamente" });

    } catch (error) {
        console.error('❌ Error al actualizar perfil:', error);
        res.status(500).json({ message: "Error del servidor" });
    }
};


exports.login = async (req, res) => {
    try {
        const { correo, password } = req.body;

        if (!correo || !password) {
            return res.status(400).json({ message: "Correo y contraseña son obligatorios" });
        }

        const sql = "SELECT * FROM Usuario WHERE correo = ?";

        const [results] = await db.query(sql, [correo]);

        if (results.length === 0) {
            return res.status(404).json({ message: "Usuario no encontrado" });
        }

        const user = results[0];

        const validPassword = await bcrypt.compare(password, user.passwordHash);

        if (!validPassword) {
            return res.status(401).json({ message: "Contraseña incorrecta" });
        }

        const token = jwt.sign(
            { idUsuario: user.idUsuario },
            process.env.JWT_SECRET,
            { expiresIn: "2h" }
        );

        res.json({
            message: "Login exitoso",
            token
        });

    } catch (error) {
        console.error(error);
        res.status(500).json({ message: "Error del servidor" });
    }
};

