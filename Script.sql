-- Alke Wallet - 
-- Módulo 5: Fundamentos de bases de datos relacionales

-- 1. Crear Base de Datos y uso
CREATE DATABASE IF NOT EXISTS AlkeWallet;
USE AlkeWallet;

-- 2. Definición de tablas (DDL)
CREATE TABLE IF NOT EXISTS moneda (
    currency_id INT AUTO_INCREMENT PRIMARY KEY,
    currency_name VARCHAR(50) NOT NULL,
    currency_symbol VARCHAR(10) NOT NULL,
    UNIQUE (currency_name),
    UNIQUE (currency_symbol)
);

CREATE TABLE IF NOT EXISTS usuario (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    saldo DECIMAL(18,2) NOT NULL DEFAULT 0.00,
    currency_id INT NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (currency_id) REFERENCES moneda(currency_id) ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE IF NOT EXISTS transaccion (
    transaction_id INT AUTO_INCREMENT PRIMARY KEY,
    sender_user_id INT NOT NULL,
    receiver_user_id INT NOT NULL,
    currency_id INT NOT NULL,
    importe DECIMAL(18,2) NOT NULL,
    transaction_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    detalle VARCHAR(255),
    FOREIGN KEY (sender_user_id) REFERENCES usuario(user_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    FOREIGN KEY (receiver_user_id) REFERENCES usuario(user_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    FOREIGN KEY (currency_id) REFERENCES moneda(currency_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CHECK (importe > 0)
);

-- 3. Datos de prueba (INSERT)
INSERT INTO moneda (currency_name, currency_symbol) VALUES
('Peso chileno','CLP'),
('Dólar estadounidense','USD'),
('Euro','EUR');

INSERT INTO usuario (nombre, email, password, saldo, currency_id) VALUES
('Juan Perez','juanperez@email.com','123456',1500000.00,1),
('María Gómez','mariagomez@email.com','password',1200000.00,1),
('Ana Ruiz','anar@gmail.com','pass123',500.00,2);

INSERT INTO transaccion (sender_user_id, receiver_user_id, currency_id, importe, transaction_date, detalle) VALUES
(1,2,1,250000.00,'2026-04-01 10:00:00','Transferencia a María'),
(2,1,1,50000.00,'2026-04-01 12:00:00','Devolución a Juan'),
(1,3,2,20.00,'2026-04-01 15:30:00','Envio a Ana en USD');

-- 4. Consultas solicitadas
-- 4.1 Obtener el nombre de la moneda elegida por un usuario específico
SELECT u.user_id, u.nombre, u.email, m.currency_name, m.currency_symbol
FROM usuario u
JOIN moneda m ON u.currency_id = m.currency_id
WHERE u.user_id = 1;

-- 4.2 Obtener todas las transacciones registradas
SELECT t.transaction_id, t.sender_user_id, su.nombre AS sender_name,
       t.receiver_user_id, ru.nombre AS receiver_name,
       m.currency_name, t.importe, t.transaction_date, t.detalle
FROM transaccion t
JOIN usuario su ON t.sender_user_id = su.user_id
JOIN usuario ru ON t.receiver_user_id = ru.user_id
JOIN moneda m ON t.currency_id = m.currency_id
ORDER BY t.transaction_date DESC;

-- 4.3 Obtener todas las transacciones realizadas por un usuario específico
SELECT t.transaction_id, t.sender_user_id, su.nombre AS sender_name,
       t.receiver_user_id, ru.nombre AS receiver_name,
       m.currency_name, t.importe, t.transaction_date, t.detalle
FROM transaccion t
JOIN usuario su ON t.sender_user_id = su.user_id
JOIN usuario ru ON t.receiver_user_id = ru.user_id
JOIN moneda m ON t.currency_id = m.currency_id
WHERE t.sender_user_id = 1 OR t.receiver_user_id = 1
ORDER BY t.transaction_date DESC;

-- 4.4 Usar DML para modificar correo electrónico de usuario específico
UPDATE usuario
SET email = 'juan.perez@alke.com'
WHERE user_id = 1;

-- 4.5 Eliminar datos de una transacción (fila completa)
DELETE FROM transaccion
WHERE transaction_id = 3;

-- 5. Ejemplo transaccional ACID
START TRANSACTION;

-- Simular transferencia segura de saldo
UPDATE usuario SET saldo = saldo - 100000.00 WHERE user_id = 1;
UPDATE usuario SET saldo = saldo + 100000.00 WHERE user_id = 2;
INSERT INTO transaccion (sender_user_id, receiver_user_id, currency_id, importe, transaction_date, detalle)
VALUES (1, 2, 1, 100000.00, NOW(), 'Transferencia ACID ejemplo');

COMMIT;

-- 6. Consultas extra para verificación
SELECT * FROM usuario;
SELECT * FROM moneda;
SELECT * FROM transaccion;
