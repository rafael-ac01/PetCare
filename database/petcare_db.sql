
-- =====================================
-- PROYECTO PETCARE
-- Base de datos inicial
-- =====================================

CREATE DATABASE IF NOT EXISTS petcare_db;

USE petcare_db;

-- Tabla de mascotas
CREATE TABLE IF NOT EXISTS mascotas (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    especie VARCHAR(50) NOT NULL,
    raza VARCHAR(100),
    fecha_nacimiento DATE,
    peso DECIMAL(5,2),
    sexo VARCHAR(20),
    descripcion TEXT
);

-- Tabla de citas veterinarias
CREATE TABLE IF NOT EXISTS citas (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    mascota_id BIGINT NOT NULL,
    veterinario VARCHAR(100) NOT NULL,
    fecha_hora DATETIME NOT NULL,
    motivo VARCHAR(255) NOT NULL,
    estado VARCHAR(30) DEFAULT 'Pendiente',

    CONSTRAINT fk_citas_mascotas
    FOREIGN KEY (mascota_id)
    REFERENCES mascotas(id)
    ON DELETE CASCADE
);
