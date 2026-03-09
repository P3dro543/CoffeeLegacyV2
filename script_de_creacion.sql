-- =========================================
-- CREACIÓN DE BASE DE DATOS
-- =========================================
CREATE DATABASE romero_cafe_legacy
CHARACTER SET utf8mb4
COLLATE utf8mb4_unicode_ci;

USE romero_cafe_legacy;

-- =========================================
-- TABLA USUARIO
-- =========================================
CREATE TABLE Usuario (
    idUsuario INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    correo VARCHAR(150) NOT NULL UNIQUE,
    passwordHash VARCHAR(255) NOT NULL,
    telefono VARCHAR(20),
    direccion VARCHAR(255),
    fechaRegistro DATETIME DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- =========================================
-- TABLA ORIGEN CAFE
-- =========================================
CREATE TABLE OrigenCafe (
    idOrigen INT AUTO_INCREMENT PRIMARY KEY,
    region VARCHAR(100) NOT NULL,
    proceso VARCHAR(100) NOT NULL,
    tipoGrano VARCHAR(100) NOT NULL
) ENGINE=InnoDB;

-- =========================================
-- TABLA PRODUCTO
-- =========================================
CREATE TABLE Producto (
    idProducto INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(150) NOT NULL,
    precio DECIMAL(10,2) NOT NULL,
    disponibilidad BOOLEAN DEFAULT TRUE,
    imagen VARCHAR(255),
    idOrigen INT NOT NULL,
    
    CONSTRAINT fk_producto_origen
        FOREIGN KEY (idOrigen)
        REFERENCES OrigenCafe(idOrigen)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
) ENGINE=InnoDB;

-- =========================================
-- TABLA CARRITO
-- =========================================
CREATE TABLE Carrito (
    idCarrito INT AUTO_INCREMENT PRIMARY KEY,
    idUsuario INT UNIQUE,
    fechaCreacion DATETIME DEFAULT CURRENT_TIMESTAMP,
    total DECIMAL(10,2) DEFAULT 0.00,

    CONSTRAINT fk_carrito_usuario
        FOREIGN KEY (idUsuario)
        REFERENCES Usuario(idUsuario)
        ON DELETE CASCADE
        ON UPDATE CASCADE
) ENGINE=InnoDB;

-- =========================================
-- TABLA DETALLE CARRITO
-- =========================================
CREATE TABLE DetalleCarrito (
    idDetalle INT AUTO_INCREMENT PRIMARY KEY,
    idCarrito INT NOT NULL,
    idProducto INT NOT NULL,
    cantidad INT NOT NULL,
    subtotal DECIMAL(10,2) NOT NULL,

    CONSTRAINT fk_detalle_carrito
        FOREIGN KEY (idCarrito)
        REFERENCES Carrito(idCarrito)
        ON DELETE CASCADE
        ON UPDATE CASCADE,

    CONSTRAINT fk_detalle_producto
        FOREIGN KEY (idProducto)
        REFERENCES Producto(idProducto)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
) ENGINE=InnoDB;

-- =========================================
-- TABLA PROMOCION
-- =========================================
CREATE TABLE Promocion (
    idPromocion INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(150) NOT NULL,
    descripcion TEXT,
    descuento DECIMAL(5,2) NOT NULL,
    fechaInicio DATE NOT NULL,
    fechaFin DATE NOT NULL
) ENGINE=InnoDB;

-- =========================================
-- TABLA COMPRA
-- =========================================
CREATE TABLE Compra (
    idCompra INT AUTO_INCREMENT PRIMARY KEY,
    idUsuario INT NOT NULL,
    fechaCompra DATETIME DEFAULT CURRENT_TIMESTAMP,
    total DECIMAL(10,2) NOT NULL,
    estado VARCHAR(50) DEFAULT 'Pagada',
    idPromocion INT NULL,

    CONSTRAINT fk_compra_usuario
        FOREIGN KEY (idUsuario)
        REFERENCES Usuario(idUsuario)
        ON DELETE CASCADE
        ON UPDATE CASCADE,

    CONSTRAINT fk_compra_promocion
        FOREIGN KEY (idPromocion)
        REFERENCES Promocion(idPromocion)
        ON DELETE SET NULL
        ON UPDATE CASCADE
) ENGINE=InnoDB;

-- =========================================
-- TABLA DETALLE COMPRA
-- =========================================
CREATE TABLE DetalleCompra (
    idDetalleCompra INT AUTO_INCREMENT PRIMARY KEY,
    idCompra INT NOT NULL,
    idProducto INT NOT NULL,
    cantidad INT NOT NULL,
    precioUnitario DECIMAL(10,2) NOT NULL,
    subtotal DECIMAL(10,2) NOT NULL,

    CONSTRAINT fk_detallecompra_compra
        FOREIGN KEY (idCompra)
        REFERENCES Compra(idCompra)
        ON DELETE CASCADE
        ON UPDATE CASCADE,

    CONSTRAINT fk_detallecompra_producto
        FOREIGN KEY (idProducto)
        REFERENCES Producto(idProducto)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
) ENGINE=InnoDB;

-- =========================================
-- TABLA PROYECTO MARCA
-- =========================================
CREATE TABLE ProyectoMarca (
    idProyecto INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(150) NOT NULL,
    descripcion TEXT,
    fechaInicio DATE,
    fechaFin DATE
) ENGINE=InnoDB;

-- =========================================
-- ÍNDICES EXTRA (Rendimiento)
-- =========================================
CREATE INDEX idx_producto_origen ON Producto(idOrigen);
CREATE INDEX idx_compra_usuario ON Compra(idUsuario);
CREATE INDEX idx_detallecarrito_carrito ON DetalleCarrito(idCarrito);
CREATE INDEX idx_detallecompra_compra ON DetalleCompra(idCompra);
