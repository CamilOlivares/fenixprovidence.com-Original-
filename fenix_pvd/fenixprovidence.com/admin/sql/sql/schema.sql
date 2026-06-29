-- ============================================================
--  FÉNIX BAR LOUNGE — Esquema de Base de Datos
--  db_fenix_bar | MySQL 8+ / MariaDB 10.6+
--  Generado: 2026-03-16
-- ============================================================

SET NAMES utf8mb4;
SET time_zone = '-04:00'; -- Chile Continental

-- ------------------------------------------------------------
-- 1. USUARIOS / SESIONES
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `usuarios` (
  `id`          INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  `nombre`      VARCHAR(100)  NOT NULL,
  `email`       VARCHAR(150)  NOT NULL UNIQUE,
  `password`    VARCHAR(255)  NOT NULL COMMENT 'bcrypt hash',
  `rol`         ENUM('admin','manager','bartender','mesero','cocinero','host') NOT NULL DEFAULT 'mesero',
  `cargo`       VARCHAR(100)  DEFAULT NULL,
  `avatar`      VARCHAR(10)   DEFAULT NULL COMMENT 'iniciales 2 chars',
  `activo`      TINYINT(1)    NOT NULL DEFAULT 1,
  `created_at`  TIMESTAMP     DEFAULT CURRENT_TIMESTAMP,
  `updated_at`  TIMESTAMP     DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Usuarios iniciales (password = fenix2026 hasheado)
INSERT INTO `usuarios` (`nombre`, `email`, `password`, `rol`, `cargo`, `avatar`) VALUES
('René Toro',         'rene@fenix.com',    '$2y$12$placeholder_admin',   'admin',     'Admin / Asesor Matriz', 'RT'),
('María González',    'maria@fenix.com',   '$2y$12$placeholder_mgr',     'manager',   'Gerente de Local',      'MG'),
('Carlos Vega',       'carlos@fenix.com',  '$2y$12$placeholder_bar',     'bartender', 'Bartender Senior',      'CV'),
('Ana Martínez',      'ana@fenix.com',     '$2y$12$placeholder_mes',     'mesero',    'Mesera',                'AM'),
('Pedro Rojas',       'pedro@fenix.com',   '$2y$12$placeholder_coc',     'cocinero',  'Chef de Cocina',        'PR'),
('Sofía Herrera',     'sofia@fenix.com',   '$2y$12$placeholder_host',    'host',      'Hostess',               'SH');

-- ------------------------------------------------------------
-- 2. INVENTARIO
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `inventario` (
  `id`               INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  `nombre`           VARCHAR(150)  NOT NULL,
  `categoria`        ENUM('licores','cervezas','mixers','vinos','comida','limpieza','otros') NOT NULL DEFAULT 'otros',
  `tipo_unidad`      ENUM('volumen','peso','unidad') NOT NULL DEFAULT 'unidad',
  `unidad`           VARCHAR(20)   NOT NULL DEFAULT 'unidad' COMMENT 'ml, L, g, kg, unidad, etc.',
  `capacidad_total`  DECIMAL(10,2) DEFAULT NULL COMMENT 'ml o g por botella/envase',
  `stock_actual`     DECIMAL(10,2) NOT NULL DEFAULT 0,
  `stock_minimo`     DECIMAL(10,2) NOT NULL DEFAULT 0,
  `porcion_std`      DECIMAL(10,2) DEFAULT NULL COMMENT 'ml/g por porción estándar',
  `porcion_unidad`   VARCHAR(30)   DEFAULT NULL,
  `precio_costo`     DECIMAL(10,2) NOT NULL DEFAULT 0,
  `proveedor`        VARCHAR(150)  DEFAULT NULL,
  `observaciones`    TEXT          DEFAULT NULL,
  `activo`           TINYINT(1)    NOT NULL DEFAULT 1,
  `created_at`       TIMESTAMP     DEFAULT CURRENT_TIMESTAMP,
  `updated_at`       TIMESTAMP     DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ------------------------------------------------------------
-- 3. MENÚ
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `menu_categorias` (
  `id`     INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  `nombre` VARCHAR(100) NOT NULL,
  `orden`  TINYINT UNSIGNED DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `menu_items` (
  `id`           INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  `categoria_id` INT UNSIGNED NOT NULL,
  `nombre`       VARCHAR(150) NOT NULL,
  `descripcion`  TEXT         DEFAULT NULL,
  `precio`       DECIMAL(8,0) NOT NULL DEFAULT 0,
  `disponible`   TINYINT(1)   NOT NULL DEFAULT 1,
  `imagen_url`   VARCHAR(255) DEFAULT NULL,
  `created_at`   TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (`categoria_id`) REFERENCES `menu_categorias`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Ingredientes por plato (para costeo por gramaje)
CREATE TABLE IF NOT EXISTS `menu_recetas` (
  `id`             INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  `menu_item_id`   INT UNSIGNED NOT NULL,
  `inventario_id`  INT UNSIGNED NOT NULL,
  `cantidad`       DECIMAL(10,2) NOT NULL COMMENT 'en la unidad del inventario',
  FOREIGN KEY (`menu_item_id`)  REFERENCES `menu_items`(`id`)  ON DELETE CASCADE,
  FOREIGN KEY (`inventario_id`) REFERENCES `inventario`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ------------------------------------------------------------
-- 4. MESAS
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `mesas` (
  `id`       INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  `numero`   VARCHAR(10)  NOT NULL UNIQUE,
  `zona`     VARCHAR(50)  DEFAULT 'Salón',
  `capacidad` TINYINT UNSIGNED DEFAULT 4,
  `estado`   ENUM('libre','ocupada','reservada','bloqueada') NOT NULL DEFAULT 'libre'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT INTO `mesas` (`numero`, `zona`, `capacidad`) VALUES
('M1','Salón',4),('M2','Salón',4),('M3','Salón',6),('M4','Salón',2),
('M5','Terraza',4),('M6','Terraza',4),('B1','Barra',2),('B2','Barra',2),
('VIP1','VIP',8),('VIP2','VIP',6);

-- ------------------------------------------------------------
-- 5. COMANDAS
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `comandas` (
  `id`           INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  `mesa_id`      INT UNSIGNED DEFAULT NULL,
  `mesa_label`   VARCHAR(20)  DEFAULT NULL COMMENT 'para llevar / delivery',
  `mesero_id`    INT UNSIGNED DEFAULT NULL,
  `estado`       ENUM('abierta','enviada_cocina','lista','cobrada','cancelada') NOT NULL DEFAULT 'abierta',
  `notas`        TEXT         DEFAULT NULL,
  `metodo_pago`  ENUM('efectivo','tarjeta','transferencia','cortesia') DEFAULT NULL,
  `total`        DECIMAL(10,0) DEFAULT 0,
  `created_at`   TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
  `updated_at`   TIMESTAMP    DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (`mesa_id`)   REFERENCES `mesas`(`id`) ON DELETE SET NULL,
  FOREIGN KEY (`mesero_id`) REFERENCES `usuarios`(`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `comanda_items` (
  `id`          INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  `comanda_id`  INT UNSIGNED NOT NULL,
  `menu_item_id` INT UNSIGNED DEFAULT NULL,
  `nombre`      VARCHAR(150) NOT NULL COMMENT 'snapshot del nombre',
  `precio`      DECIMAL(8,0) NOT NULL,
  `cantidad`    TINYINT UNSIGNED NOT NULL DEFAULT 1,
  `notas`       VARCHAR(255) DEFAULT NULL,
  `estado`      ENUM('pendiente','en_proceso','listo','cancelado') NOT NULL DEFAULT 'pendiente',
  `destino`     ENUM('cocina','barra') NOT NULL DEFAULT 'cocina',
  FOREIGN KEY (`comanda_id`)   REFERENCES `comandas`(`id`) ON DELETE CASCADE,
  FOREIGN KEY (`menu_item_id`) REFERENCES `menu_items`(`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ------------------------------------------------------------
-- 6. FINANZAS
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `finanzas_ingresos` (
  `id`          INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  `comanda_id`  INT UNSIGNED DEFAULT NULL COMMENT 'NULL = ingreso manual',
  `fecha`       DATE         NOT NULL,
  `categoria`   ENUM('ventas_comida','ventas_bebidas','eventos','cover','otros') NOT NULL DEFAULT 'otros',
  `descripcion` VARCHAR(255) DEFAULT NULL,
  `monto`       DECIMAL(10,0) NOT NULL,
  `metodo_pago` ENUM('efectivo','tarjeta','transferencia','cortesia') DEFAULT 'efectivo',
  `origen`      ENUM('comanda','manual') NOT NULL DEFAULT 'manual',
  `usuario_id`  INT UNSIGNED DEFAULT NULL,
  `created_at`  TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (`comanda_id`) REFERENCES `comandas`(`id`) ON DELETE SET NULL,
  FOREIGN KEY (`usuario_id`) REFERENCES `usuarios`(`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `finanzas_egresos` (
  `id`          INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  `fecha`       DATE         NOT NULL,
  `categoria`   ENUM('arriendo','nomina','proveedores','servicios','marketing','mantencion','otros') NOT NULL DEFAULT 'otros',
  `descripcion` VARCHAR(255) NOT NULL,
  `monto`       DECIMAL(10,0) NOT NULL,
  `recurrente`  TINYINT(1)   NOT NULL DEFAULT 0,
  `estado`      ENUM('pagado','pendiente') NOT NULL DEFAULT 'pendiente',
  `usuario_id`  INT UNSIGNED DEFAULT NULL,
  `created_at`  TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (`usuario_id`) REFERENCES `usuarios`(`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ------------------------------------------------------------
-- 7. CAPEX
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `capex` (
  `id`            INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  `item`          VARCHAR(200) NOT NULL,
  `categoria`     VARCHAR(100) DEFAULT NULL,
  `presupuesto`   DECIMAL(10,0) NOT NULL DEFAULT 0,
  `real`          DECIMAL(10,0) NOT NULL DEFAULT 0,
  `estado`        ENUM('pendiente','en_proceso','completado','cancelado') NOT NULL DEFAULT 'pendiente',
  `proveedor`     VARCHAR(150) DEFAULT NULL,
  `fecha_estimada` DATE        DEFAULT NULL,
  `observaciones` TEXT         DEFAULT NULL,
  `usuario_id`    INT UNSIGNED DEFAULT NULL,
  `created_at`    TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
  `updated_at`    TIMESTAMP    DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (`usuario_id`) REFERENCES `usuarios`(`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ------------------------------------------------------------
-- 8. PERSONAL — TAREAS Y ANOTACIONES
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `tareas` (
  `id`           INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  `descripcion`  TEXT         NOT NULL,
  `responsable_id` INT UNSIGNED DEFAULT NULL,
  `fase`         VARCHAR(100) DEFAULT NULL,
  `fecha_limite` DATE         DEFAULT NULL,
  `prioridad`    ENUM('alta','media','baja') NOT NULL DEFAULT 'media',
  `estado`       ENUM('pendiente','en_proceso','completada','cancelada') NOT NULL DEFAULT 'pendiente',
  `observaciones` TEXT        DEFAULT NULL,
  `creado_por`   INT UNSIGNED DEFAULT NULL,
  `created_at`   TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
  `updated_at`   TIMESTAMP    DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (`responsable_id`) REFERENCES `usuarios`(`id`) ON DELETE SET NULL,
  FOREIGN KEY (`creado_por`)     REFERENCES `usuarios`(`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `anotaciones_personal` (
  `id`          INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  `usuario_id`  INT UNSIGNED NOT NULL,
  `tipo`        ENUM('positiva','negativa','neutra','incidencia') NOT NULL DEFAULT 'neutra',
  `texto`       TEXT         NOT NULL,
  `creado_por`  INT UNSIGNED DEFAULT NULL,
  `created_at`  TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (`usuario_id`) REFERENCES `usuarios`(`id`) ON DELETE CASCADE,
  FOREIGN KEY (`creado_por`) REFERENCES `usuarios`(`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ------------------------------------------------------------
-- 9. CLIENTES (CRM)
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `clientes` (
  `id`           INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  `nombre`       VARCHAR(150) NOT NULL,
  `email`        VARCHAR(150) DEFAULT NULL,
  `telefono`     VARCHAR(30)  DEFAULT NULL,
  `categoria`    ENUM('VIP','regular','ocasional','nuevo') NOT NULL DEFAULT 'nuevo',
  `visitas`      INT UNSIGNED NOT NULL DEFAULT 0,
  `gasto_total`  DECIMAL(12,0) NOT NULL DEFAULT 0,
  `notas`        TEXT          DEFAULT NULL,
  `activo`       TINYINT(1)    NOT NULL DEFAULT 1,
  `created_at`   TIMESTAMP     DEFAULT CURRENT_TIMESTAMP,
  `updated_at`   TIMESTAMP     DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `clientes_anotaciones` (
  `id`          INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  `cliente_id`  INT UNSIGNED NOT NULL,
  `texto`       TEXT         NOT NULL,
  `usuario_id`  INT UNSIGNED DEFAULT NULL,
  `created_at`  TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (`cliente_id`) REFERENCES `clientes`(`id`) ON DELETE CASCADE,
  FOREIGN KEY (`usuario_id`) REFERENCES `usuarios`(`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ------------------------------------------------------------
-- 10. DESCUENTOS / PROMOCIONES
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `descuentos` (
  `id`           INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  `nombre`       VARCHAR(150) NOT NULL,
  `tipo`         ENUM('porcentaje','monto_fijo','2x1','cortesia') NOT NULL DEFAULT 'porcentaje',
  `valor`        DECIMAL(8,2) NOT NULL DEFAULT 0,
  `aplica_a`     ENUM('toda_cuenta','item','categoria','fidelidad') NOT NULL DEFAULT 'toda_cuenta',
  `activo`       TINYINT(1)   NOT NULL DEFAULT 1,
  `fecha_inicio` DATE         DEFAULT NULL,
  `fecha_fin`    DATE         DEFAULT NULL,
  `created_at`   TIMESTAMP    DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ------------------------------------------------------------
-- 11. MENSAJERÍA INTERNA
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `mensajes` (
  `id`           INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  `de_usuario`   INT UNSIGNED NOT NULL,
  `para_usuario` INT UNSIGNED DEFAULT NULL COMMENT 'NULL = broadcast',
  `asunto`       VARCHAR(200) DEFAULT NULL,
  `cuerpo`       TEXT         NOT NULL,
  `leido`        TINYINT(1)   NOT NULL DEFAULT 0,
  `created_at`   TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (`de_usuario`)   REFERENCES `usuarios`(`id`) ON DELETE CASCADE,
  FOREIGN KEY (`para_usuario`) REFERENCES `usuarios`(`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ------------------------------------------------------------
-- 12. RESERVAS
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `reservas` (
  `id`           INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  `cliente_id`   INT UNSIGNED DEFAULT NULL,
  `nombre`       VARCHAR(150) NOT NULL,
  `telefono`     VARCHAR(30)  DEFAULT NULL,
  `fecha`        DATE         NOT NULL,
  `hora`         TIME         NOT NULL,
  `personas`     TINYINT UNSIGNED NOT NULL DEFAULT 2,
  `mesa_id`      INT UNSIGNED DEFAULT NULL,
  `notas`        TEXT         DEFAULT NULL,
  `estado`       ENUM('confirmada','pendiente','cancelada','completada') NOT NULL DEFAULT 'pendiente',
  `created_at`   TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (`cliente_id`) REFERENCES `clientes`(`id`) ON DELETE SET NULL,
  FOREIGN KEY (`mesa_id`)    REFERENCES `mesas`(`id`)    ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

