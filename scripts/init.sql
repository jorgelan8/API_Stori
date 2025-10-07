-- Script de inicialización de la base de datos MySQL para API Stori
-- Este script se ejecuta automáticamente cuando se crea el contenedor MySQL

-- Crear la base de datos si no existe (aunque ya se crea automáticamente)
CREATE DATABASE IF NOT EXISTS stori_example CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- Usar la base de datos
USE stori_example;

-- Crear tabla de transacciones (las migraciones se ejecutarán automáticamente desde la aplicación)
-- Esta tabla se crea aquí como respaldo, pero la aplicación maneja las migraciones
CREATE TABLE IF NOT EXISTS user_transaction (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    datetime DATETIME NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_user_id (user_id),
    INDEX idx_datetime (datetime),
    INDEX idx_user_datetime (user_id, datetime),
    INDEX idx_user_amount (user_id, amount),
    INDEX idx_datetime_range (datetime, user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Crear usuario específico para la aplicación (si no existe)
-- Nota: El usuario ya se crea automáticamente con las variables de entorno
-- CREATE USER IF NOT EXISTS 'api_user'@'%' IDENTIFIED BY 'rootpassword';
-- GRANT ALL PRIVILEGES ON api_stori.* TO 'api_user'@'%';
-- FLUSH PRIVILEGES;

-- Mostrar información de la base de datos
SELECT 'Database initialized successfully' as status;
SELECT 'Tables created:' as info;
SHOW TABLES;
