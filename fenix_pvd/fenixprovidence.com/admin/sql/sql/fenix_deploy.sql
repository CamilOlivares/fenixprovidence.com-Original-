-- ============================================================
--  FÉNIX COFFEE & LOUNGE — DEPLOY MASTER SQL
--  fenix_deploy.sql
--  Generado: 2026-05-22
--  Ejecutar en orden. Compatible con MySQL 8 / MariaDB 10.6+
--  ADVERTENCIA: Ejecutar solo en DB vacía o nueva instalación.
--               Para actualizar un servidor existente, usar
--               los migrate_*.sql individuales.
-- ============================================================

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;


-- ============================================================
-- ARCHIVO: schema.sql
-- ============================================================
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



-- ============================================================
-- ARCHIVO: migrate_gastos_campos.sql
-- ============================================================
-- ============================================================
--  FÉNIX BAR LOUNGE — Migración: campos adicionales en finanzas_egresos
--  Archivo: sql/migrate_gastos_campos.sql
--  Ejecutar UNA SOLA VEZ contra db_fenix_bar
--  Fecha: 2026-04-01
-- ============================================================

-- 1. Agregar columna proveedor (después de descripcion)
ALTER TABLE `finanzas_egresos`
  ADD COLUMN `proveedor` VARCHAR(150) DEFAULT NULL AFTER `descripcion`;

-- 2. Agregar columna metodo_pago (después de monto)
ALTER TABLE `finanzas_egresos`
  ADD COLUMN `metodo_pago` ENUM('efectivo','tarjeta','transferencia','cheque') DEFAULT 'transferencia' AFTER `monto`;

-- 3. Agregar columna observaciones (después de estado)
ALTER TABLE `finanzas_egresos`
  ADD COLUMN `observaciones` TEXT DEFAULT NULL AFTER `estado`;

-- 4. Ampliar ENUM de categoria para incluir 'licencias'
ALTER TABLE `finanzas_egresos`
  MODIFY COLUMN `categoria`
    ENUM('arriendo','nomina','proveedores','servicios','marketing','mantencion','licencias','otros')
    NOT NULL DEFAULT 'otros';

-- 5. Ampliar ENUM de estado para incluir 'recurrente' como alias visual
--    (Nota: 'Recurrente' se maneja con recurrente=1, estado='pendiente' en la lógica)
--    No se modifica estado para mantener compatibilidad con finanzas.php

-- ============================================================
-- VERIFICACIÓN post-ejecución:
-- DESCRIBE finanzas_egresos;
-- ============================================================


-- ============================================================
-- ARCHIVO: migrate_personal_fields.sql
-- ============================================================
-- ============================================================
--  FÉNIX BAR LOUNGE — Migración: campos adicionales de personal
--  Ejecutar una sola vez contra db_fenix_bar
--  Fecha: 2026-03-27
-- ============================================================

ALTER TABLE `usuarios`
  ADD COLUMN IF NOT EXISTS `telefono`      VARCHAR(30)                                        DEFAULT NULL   AFTER `avatar`,
  ADD COLUMN IF NOT EXISTS `turno`         ENUM('Diurno','Nocturno','Mixto')                  DEFAULT NULL   AFTER `telefono`,
  ADD COLUMN IF NOT EXISTS `contrato`      ENUM('Full-time','Part-time','Por llamado')         DEFAULT NULL   AFTER `turno`,
  ADD COLUMN IF NOT EXISTS `salario`       DECIMAL(10,2)                                      DEFAULT NULL   AFTER `contrato`,
  ADD COLUMN IF NOT EXISTS `fecha_ingreso` DATE                                                DEFAULT NULL   AFTER `salario`,
  ADD COLUMN IF NOT EXISTS `observaciones` TEXT                                                DEFAULT NULL   AFTER `fecha_ingreso`;


-- ============================================================
-- ARCHIVO: migrate_etapas.sql
-- ============================================================
-- ============================================================
--  MIGRACIÓN: Tabla etapas + FK en tareas
--  Ejecutar UNA sola vez en producción
--  Fecha: 2026-03-16
-- ============================================================

-- 1. Crear tabla etapas
CREATE TABLE IF NOT EXISTS etapas (
  id           INT AUTO_INCREMENT PRIMARY KEY,
  nombre       VARCHAR(150)  NOT NULL,
  descripcion  TEXT          DEFAULT NULL,
  responsable  VARCHAR(100)  DEFAULT NULL,
  duracion     VARCHAR(50)   DEFAULT NULL,       -- Ej: "2 semanas"
  estado       ENUM('pendiente','en_curso','completada','cancelada') DEFAULT 'pendiente',
  progreso     TINYINT       DEFAULT 0,          -- 0–100
  fecha_inicio DATE          DEFAULT NULL,
  fecha_fin    DATE          DEFAULT NULL,
  orden        INT           DEFAULT 0,
  created_at   TIMESTAMP     DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 2. Agregar columna etapa_id a tareas (si no existe)
ALTER TABLE tareas
  ADD COLUMN IF NOT EXISTS etapa_id INT NULL AFTER fase;

-- 3. (Opcional) índice para FK
ALTER TABLE tareas
  ADD INDEX IF NOT EXISTS idx_etapa_id (etapa_id);


-- ============================================================
-- ARCHIVO: migrate_categoria_tareas.sql
-- ============================================================
-- ============================================================
--  MIGRACIÓN: Columna categoría en tareas
--  Ejecutar UNA sola vez
-- ============================================================
ALTER TABLE tareas
  ADD COLUMN IF NOT EXISTS categoria VARCHAR(80) DEFAULT NULL AFTER etapa_id;

ALTER TABLE tareas
  ADD INDEX IF NOT EXISTS idx_categoria (categoria);


-- ============================================================
-- ARCHIVO: migrate_mesas_plano.sql
-- ============================================================
-- ============================================================
--  FÉNIX BAR LOUNGE — Migración: Mesas según Plano Real
--  Planimetría General · Distribución con Zona DJ y VIP Abiertos
--  Superficie Total: 68.4 m² · Providence, Rhode Island
--  Ejecutar UNA SOLA VEZ contra db_fenix_bar
--  Fecha: 2026-04-01
-- ============================================================

-- Precaución: esto borra y reemplaza todas las mesas.
-- Las comandas activas con mesa_id quedarán con mesa_id=NULL (SET NULL).
-- Revisar comandas abiertas ANTES de ejecutar.

SET FOREIGN_KEY_CHECKS = 0;

DELETE FROM `mesas`;
ALTER TABLE `mesas` AUTO_INCREMENT = 1;

SET FOREIGN_KEY_CHECKS = 1;

-- ============================================================
--  ZONA SALÓN — 6 mesas de 0.75 x 0.75 m · 4 PAX c/u
--  Capacidad total salón: 24 personas
-- ============================================================
INSERT INTO `mesas` (`numero`, `zona`, `capacidad`, `estado`) VALUES
('M1', 'Salón', 4, 'libre'),
('M2', 'Salón', 4, 'libre'),
('M3', 'Salón', 4, 'libre'),
('M4', 'Salón', 4, 'libre'),
('M5', 'Salón', 4, 'libre'),
('M6', 'Salón', 4, 'libre');

-- ============================================================
--  ZONA BARRA — 3.00 x 3.20 m · 8-10 stools
--  Con botellera retroiluminada, máquina de hielo, área prep
-- ============================================================
INSERT INTO `mesas` (`numero`, `zona`, `capacidad`, `estado`) VALUES
('B1', 'Barra', 10, 'libre');

-- ============================================================
--  ZONA VIP — Derecha del local, 4 sectores apilados verticalmente
--  Con separación por jardineras/plantas, señalética VIP acrílica
--  VIP1 y VIP2: 2.10 x 2.00 m · VIP3 y VIP4: 2.10 x 1.90 m
-- ============================================================
INSERT INTO `mesas` (`numero`, `zona`, `capacidad`, `estado`) VALUES
('VIP1', 'VIP', 6, 'libre'),   -- 2.10 x 2.00 m — sector VIP superior
('VIP2', 'VIP', 6, 'libre'),   -- 2.10 x 2.00 m
('VIP3', 'VIP', 5, 'libre'),   -- 2.10 x 1.90 m
('VIP4', 'VIP', 5, 'libre');   -- 2.10 x 1.90 m — sector VIP inferior

-- ============================================================
--  VIP ABIERTO — Zona izquierda junto a Zona DJ
--  2.10 x 2.00 m · Sofás lounge, ambiente semi-privado
-- ============================================================
INSERT INTO `mesas` (`numero`, `zona`, `capacidad`, `estado`) VALUES
('VIPA', 'VIP', 6, 'libre');   -- VIP Abierto · sin separación física

-- ============================================================
--  RESUMEN DE CAPACIDAD (según plano)
--  Salón (mesas):   6 × 4 = 24 personas
--  Barra:           1 × 10 = 10 personas
--  VIP (4 zonas):   6+6+5+5 = 22 personas
--  VIP Abierto:     1 × 6  =  6 personas
--  TOTAL ESTIMADO:  50–58 personas (rango planimetría)
-- ============================================================

-- Verificación post-ejecución:
-- SELECT zona, COUNT(*) as mesas, SUM(capacidad) as aforo FROM mesas GROUP BY zona;


-- ============================================================
-- ARCHIVO: migrate_mensajes.sql
-- ============================================================
-- ============================================================
--  FENIX BAR LOUNGE - Migracion: Tabla mensajeria interna
--  Archivo: sql/migrate_mensajes.sql
--  Ejecutar UNA SOLA VEZ contra db_fenix_bar
-- ============================================================

CREATE TABLE IF NOT EXISTS `mensajes` (
  `id`           INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  `canal`        VARCHAR(50)  NOT NULL DEFAULT 'general',
  `remitente_id` INT UNSIGNED NOT NULL,
  `contenido`    TEXT         NOT NULL,
  `leido`        TINYINT(1)   NOT NULL DEFAULT 0,
  `created_at`   TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  KEY `idx_canal`        (`canal`),
  KEY `idx_remitente`    (`remitente_id`),
  KEY `idx_created`      (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Mensajes de ejemplo para General Fenix (remitente_id = 1 = Rene)
INSERT INTO `mensajes` (canal, remitente_id, contenido, leido, created_at) VALUES
('general', 1, 'Buenos dias equipo. Hoy tenemos 2 reservas VIP: mesa B a las 20:30 y D a las 21:00. Confirmar disponibilidad.', 1, NOW() - INTERVAL 4 HOUR),
('general', 1, 'Recuerden revisar el inventario de licores antes de abrir. Gracias.', 1, NOW() - INTERVAL 2 HOUR);

-- Verificacion:
-- SELECT canal, COUNT(*) FROM mensajes GROUP BY canal;


-- ============================================================
-- ARCHIVO: migrate_movimientos.sql
-- ============================================================
-- ============================================================
--  FÉNIX BAR LOUNGE — Migración: Movimientos de Inventario
--  Archivo: sql/migrate_movimientos.sql
--  Ejecutar UNA VEZ en la base de datos db_fenix_bar
-- ============================================================

-- ------------------------------------------------------------
--  Tabla principal de movimientos de stock
--  Registra toda entrada, salida o ajuste de cualquier ítem
--  del inventario, con quién lo hizo y cuándo.
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `movimientos_inventario` (
  `id`               INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  `inventario_id`    INT UNSIGNED NOT NULL,
  `tipo`             ENUM('entrada','ajuste','merma','consumo') NOT NULL
                     COMMENT 'entrada=recepción proveedor | ajuste=inventario físico | merma=pérdida/rotura | consumo=uso fuera de comanda',
  `cantidad`         DECIMAL(10,3) NOT NULL
                     COMMENT 'Valor del movimiento en la misma unidad del ítem (ml, g, unidad). Siempre positivo.',
  `stock_antes`      DECIMAL(10,3) NOT NULL
                     COMMENT 'Stock del ítem ANTES del movimiento',
  `stock_despues`    DECIMAL(10,3) NOT NULL
                     COMMENT 'Stock del ítem DESPUÉS del movimiento',
  `motivo`           VARCHAR(255)  DEFAULT NULL
                     COMMENT 'Descripción libre del motivo (proveedor, inventario, botella rota, etc.)',
  `referencia`       VARCHAR(100)  DEFAULT NULL
                     COMMENT 'Número de factura, orden de compra, etc.',
  `usuario_id`       INT UNSIGNED  DEFAULT NULL,
  `created_at`       TIMESTAMP     DEFAULT CURRENT_TIMESTAMP,

  INDEX `idx_inventario_id` (`inventario_id`),
  INDEX `idx_created_at`    (`created_at`),
  INDEX `idx_tipo`          (`tipo`),

  FOREIGN KEY (`inventario_id`) REFERENCES `inventario`(`id`) ON DELETE CASCADE,
  FOREIGN KEY (`usuario_id`)    REFERENCES `usuarios`(`id`)   ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
  COMMENT='Audit trail completo de todos los movimientos de stock';

-- ------------------------------------------------------------
--  Vista de movimientos con información del ítem y usuario
--  Facilita los reportes sin hacer JOINs en PHP
-- ------------------------------------------------------------
CREATE OR REPLACE VIEW `v_movimientos` AS
SELECT
    m.id,
    m.tipo,
    m.cantidad,
    m.stock_antes,
    m.stock_despues,
    m.motivo,
    m.referencia,
    m.created_at,
    inv.nombre        AS item_nombre,
    inv.categoria     AS item_categoria,
    inv.unidad        AS item_unidad,
    u.nombre          AS usuario_nombre,
    u.rol             AS usuario_rol
FROM movimientos_inventario m
JOIN inventario inv ON inv.id = m.inventario_id
LEFT JOIN usuarios u   ON u.id = m.usuario_id
ORDER BY m.created_at DESC;


-- ============================================================
-- ARCHIVO: migrate_proveedores.sql
-- ============================================================
-- ============================================================
--  FÉNIX COFFEE & LOUNGE — Tabla Proveedores Orgánicos
--  migrate_proveedores.sql
--  Fuente: FENIX PROVEEDORES (Google Sheets) — Hoja LISTADO
--  Ejecutar DESPUÉS de schema.sql
-- ============================================================

SET NAMES utf8mb4;

-- ── Crear tabla proveedores ───────────────────────────────────
CREATE TABLE IF NOT EXISTS `proveedores` (
  `id`              INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  `nombre`          VARCHAR(150)  NOT NULL,
  `categoria`       VARCHAR(60)   NOT NULL COMMENT 'Frui/Veg, Quesos, Proteína, Panadería, Bebidas, Licores, Equipamiento',
  `descripcion`     TEXT          DEFAULT NULL COMMENT 'Propuesta de valor',
  `uso_en`          VARCHAR(255)  DEFAULT NULL COMMENT 'Preparaciones donde se usa',
  `precio_tier`     ENUM('bajo','medio','alto') NOT NULL DEFAULT 'medio',
  `tipo`            ENUM('principal','respuesta_rapida','relacion_comercial','escalabilidad') NOT NULL DEFAULT 'relacion_comercial',
  `direccion`       VARCHAR(255)  DEFAULT NULL,
  `email`           VARCHAR(150)  DEFAULT NULL,
  `telefono`        VARCHAR(50)   DEFAULT NULL,
  `web`             VARCHAR(255)  DEFAULT NULL,
  `instagram`       VARCHAR(100)  DEFAULT NULL,
  `tiempo_respuesta` VARCHAR(60)  DEFAULT NULL,
  `contacto`        VARCHAR(100)  DEFAULT NULL COMMENT 'Nombre de contacto directo',
  `notas`           TEXT          DEFAULT NULL,
  `activo`          TINYINT(1)    NOT NULL DEFAULT 1,
  `created_at`      TIMESTAMP     DEFAULT CURRENT_TIMESTAMP,
  `updated_at`      TIMESTAMP     DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ── Insertar todos los proveedores ────────────────────────────
INSERT INTO proveedores (nombre, categoria, descripcion, uso_en, precio_tier, tipo, direccion, email, web, instagram, tiempo_respuesta, contacto, notas) VALUES

-- ── FRUTAS & VERDURAS ─────────────────────────────────────────
('Farm Fresh Rhode Island',
 'Frui & Veg',
 'Trazabilidad + red local. Del campo local directo a tu mesa.',
 'Ensaladas, wraps, jugos, smoothies',
 'bajo', 'relacion_comercial',
 '10 Sims Ave, Providence, RI 02909',
 'info@farmfreshri.org', 'farmfreshri.org', '@farmfreshri',
 '24–48 hrs', NULL, 'Distribuye también Luna Kombucha.'),

('Urban Greens Co-op Market',
 'Frui & Veg',
 'Cooperativa comunitaria + sostenibilidad. Comunidad + identidad local.',
 'Ensaladas premium, toppings, bowls',
 'medio', 'relacion_comercial',
 '93 Cranston St, Providence, RI 02907',
 'info@urbangreens.com', 'urbangreens.com', '@urbangreenscoop',
 '24 hrs', NULL, 'Login plataforma: susana@fenixprovidence.com'),

('Confreda Farms',
 'Frui & Veg',
 'Producción estable + volumen. Granja familiar histórica de Rhode Island.',
 'Base diaria: lechugas, tomate, frutas',
 'bajo', 'escalabilidad',
 '2150 Scituate Ave, Hope, RI 02831',
 'info@confredafarms.com', 'confredafarms.com', '@confredafarms',
 '24–48 hrs', NULL, 'Para cuando el volumen de compra aumente.'),

-- ── QUESOS ───────────────────────────────────────────────────
('Narragansett Creamery',
 'Quesos',
 'Quesos frescos hechos en Rhode Island. Producto artesanal premium local.',
 'Caprese, tablas, Croissant Lounge, Ole Croissant',
 'medio', 'relacion_comercial',
 '50 Sims Ave, Providence, RI 02909',
 'info@narragansettcreamery.com', 'narragansettcreamery.com', '@narragansettcreamery',
 '24 hrs', NULL, 'Mismo barrio que Farm Fresh RI. Pedido combinado posible.'),

('Edgewood Cheese Shop',
 'Quesos',
 'Selección gourmet especializada. Curaduría experta para experiencia nocturna.',
 'Tablas mixtas premium, Fénix Signature Board, Nordic Smoked Board',
 'alto', 'relacion_comercial',
 '1828 Broad St, Cranston, RI 02905',
 'info@edgewoodcheese.com', 'edgewoodcheese.com', '@edgewoodcheese',
 '24 hrs', NULL, 'Para tablas VIP y experiencias premium.'),

-- ── PROTEÍNA ─────────────────────────────────────────────────
('The Butcher Shop',
 'Proteína',
 'Cortes frescos y consistentes. Tradición carnicera local.',
 'Proteína base para tablas y topping de boards',
 'medio', 'respuesta_rapida',
 '157 Elmgrove Ave, Providence, RI 02906',
 NULL, NULL, NULL,
 'Inmediato (teléfono)', NULL, 'Contacto directo recomendado. Sin email.'),

('Blackbird Farm',
 'Proteína',
 'Grass-fed / producción ética y responsable. Proteína premium diferenciadora.',
 'Proteína premium para tablas y experiencias especiales',
 'alto', 'relacion_comercial',
 '660 Douglas Pike, Smithfield, RI 02917',
 'info@blackbirdfarmri.com', 'blackbirdfarmri.com', '@blackbirdfarmri',
 '24–48 hrs', NULL, 'Para salmón y proteínas premium de las boards VIP.'),

-- ── PANADERÍA & CAFÉ ─────────────────────────────────────────
('Seven Stars Bakery',
 'Panadería',
 'Pan artesanal top de Providence. Panadería icónica local.',
 'Masa madre artesanal para todos los Toasts',
 'medio', 'principal',
 '820 Hope St, Providence, RI 02906',
 'info@sevenstarsbakery.com', 'sevenstarsbakery.com', '@sevenstarsbakery',
 '24 hrs', NULL, 'Proveedor principal de masa madre para Avocado Toast, Nordic Salmon Toast, etc.'),

('Borealis Coffee Company',
 'Café',
 'Café + bakery integrada. Cultura café local de Rhode Island.',
 'Café specialty para espresso, Pistachio Latte, Matcha Latte',
 'medio', 'relacion_comercial',
 '250 Bullocks Point Ave, Riverside, RI 02915',
 'hello@borealiscoffee.com', 'borealiscoffee.com', '@borealiscoffee',
 '24 hrs', NULL, 'Evaluar como proveedor de café specialty para la barra.'),

('BRIDOR',
 'Panadería',
 'LO MEJOR (TOP). De Francia a tu mesa. Croissants pre-baked y pastelería premium.',
 'French Croissant, Chocolate Croissant, Cinnamon Roll, Croissant Lounge',
 'alto', 'principal',
 NULL,
 NULL, 'america.bridor.com', NULL,
 '1 semana (orden semanal)', NULL, 'Distribuye vía Sysco. Pedido semanal. Horno 3–5 min desde congelado. Code Bridor Ready: 400015887588.'),

-- ── BASE FRÍA & GOURMET ──────────────────────────────────────
('East Side Marketplace',
 'Base Fría',
 'Mercado gourmet local. Variedad gourmet para base fría.',
 'Hummus, aceitunas marinadas, dips, garnish premium',
 'medio', 'respuesta_rapida',
 '165 Pitman St, Providence, RI 02906',
 'info@eastsidemarketplace.com', 'eastsidemarketplace.com', '@eastsidemarketplace',
 '24 hrs', NULL, 'Para respuesta rápida en urgencias de insumos fríos.'),

('Seymour Foods',
 'Base Fría',
 'Distribución regional para escalabilidad. Abastecimiento masivo.',
 'Insumos base en volumen cuando el negocio escale',
 'bajo', 'escalabilidad',
 '7 Food Terminal Plaza, New Haven, CT 06511',
 'sales@seymourfoods.com', 'seymourfoods.com', NULL,
 '24–72 hrs', NULL, 'Cuando empieces a vender fuerte. Relación comercial a largo plazo.'),

-- ── BEBIDAS ──────────────────────────────────────────────────
('Whole Foods Market',
 'Bebidas',
 'Consistencia orgánica. Cadena orgánica reconocida a nivel nacional.',
 'Jugos naturales, frutas para mocktails, smoothies',
 'medio', 'respuesta_rapida',
 '261 Waterman St, Providence, RI 02906',
 'customer.service@wholefoods.com', 'wholefoodsmarket.com', '@wholefoods',
 'Inmediato', NULL, 'Para insumos de emergencia y productos orgánicos consistentes.'),

('Luna Kombucha',
 'Bebidas',
 'Kombucha artesanal premium. Black Ginger Hibiscus.',
 'Mocktail Luna Kombucha Black Ginger Hibiscus ($7)',
 'medio', 'relacion_comercial',
 NULL, NULL, NULL, NULL,
 '24–48 hrs', NULL, 'Distribuye vía Farm Fresh Rhode Island. 12 oz / $4.99 unit. Vida útil 90 días.'),

-- ── LICORES ──────────────────────────────────────────────────
('Liquor Warehouse',
 'Licores',
 'Proveedor PRINCIPAL de toda la barra. Vodka, Whiskey, Gin, Tequila, Cognac, Cervezas, Espumantes, Bebidas.',
 'Toda la carta de Signature Cocktails y Premium Spirits',
 'bajo', 'principal',
 NULL, NULL, NULL, NULL,
 '24–48 hrs', NULL, 'Mejor precio por volumen. Proveedor central de licores.'),

('Silver Lake Liquors',
 'Licores',
 'Reposición urgente. A 1 bloque del boulevard.',
 'Urgencias de stock durante el servicio',
 'bajo', 'respuesta_rapida',
 '1 bloque del boulevard, Providence, RI', NULL, NULL, NULL,
 'Inmediato', 'Nelson', 'Contactar a Nelson directamente. Para urgencias durante turno.'),

('Summit Liquors Hartford Av',
 'Licores',
 'Relación directa con propietario. Condiciones comerciales negociables.',
 'Licores de respaldo y condiciones especiales a futuro',
 'bajo', 'relacion_comercial',
 'Hartford Ave, Providence, RI', NULL, NULL, NULL,
 'Inmediato', 'Gabriel', 'El dueño es Gabriel. Relación personal para mejores condiciones.'),

('Grapes & Grains RI',
 'Vinos',
 'Proveedor PRINCIPAL de vinos chilenos. Selección curada Valle de Chile.',
 'Toda la carta Wine Lounge (6 etiquetas chilenas)',
 'medio', 'principal',
 NULL, NULL, 'grapesandgrainsri.com', NULL,
 '24–48 hrs', NULL, 'Viu Manent, Farpoint, Casas Patronales, De Martino, Echeverría. Ver: https://www.grapesandgrainsri.com/wine/by-region/south-america/'),

-- ── EQUIPAMIENTO & AMBIENTE ──────────────────────────────────
('Hotel Collection',
 'Equipamiento',
 'Difusores de ambiente premium para hotelería y restaurantes.',
 'Difusores aromáticos de ambiente del local',
 'alto', 'relacion_comercial',
 NULL, NULL, 'hotelcollection.com', NULL,
 '3–5 días', NULL, 'https://www.hotelcollection.com — Equipamiento sensorial del espacio Fénix.'),

('WebRestaurant Store',
 'Equipamiento',
 'Equipamiento completo de sala y cocina. Vajilla y cubiertos.',
 'Cubiertos, vajilla, utensilios de servicio',
 'medio', 'principal',
 NULL, NULL, 'webstaurantstore.com', NULL,
 '3–7 días', NULL, 'Acopa Phoenix Gold 18/0 Forged Flatware Set — https://www.webstaurantstore.com/acopa-phoenix-gold-18-0-stainless-steel-forged-flatware-set-with-service-for-12-case/2678100GKIT.html');

-- ============================================================
-- VERIFICACIÓN RÁPIDA
-- ============================================================
-- SELECT categoria, COUNT(*) as total FROM proveedores GROUP BY categoria;
-- SELECT nombre, tipo, precio_tier FROM proveedores ORDER BY categoria, tipo;
-- Total esperado: 20 proveedores
-- ============================================================


-- ============================================================
-- ARCHIVO: migrate_menu_carta.sql
-- ============================================================
-- ============================================================
--  FÉNIX COFFEE & LOUNGE — Carta Definitiva (Mayo 2026)
--  migrate_menu_carta.sql
--  Fuente: CARTA-FENIX.pdf  |  fenixprovidence.com
--  Ejecutar DESPUÉS de schema.sql
-- ============================================================

SET NAMES utf8mb4;

-- Limpiar datos previos de prueba
TRUNCATE TABLE menu_recetas;
TRUNCATE TABLE menu_items;
TRUNCATE TABLE menu_categorias;

-- ============================================================
-- 1. CATEGORÍAS (en orden de la carta)
-- ============================================================
INSERT INTO menu_categorias (id, nombre, orden) VALUES
(1,  'Morning Bakery',          1),
(2,  'Toasts & Brunch',         2),
(3,  'Bowls Premium',           3),
(4,  'Tablas & Experiencias',   4),
(5,  'Pâtisserie & Desserts',   5),
(6,  'Coffee & Matcha',         6),
(7,  'Mocktails & Refresh',     7),
(8,  'Signature Cocktails',     8),
(9,  'Premium Spirits',         9),
(10, 'Wine Lounge',            10),
(11, 'Champagne & Sparkling',  11),
(12, 'Beers & Soft Drinks',    12);

-- ============================================================
-- 2. ÍTEMS DEL MENÚ
-- ============================================================

-- ── Morning Bakery (cat 1) ────────────────────────────────
INSERT INTO menu_items (categoria_id, nombre, descripcion, precio, disponible) VALUES
(1, 'French Croissant',      'Croissant mantequilla premium estilo europeo.',                                              6,  1),
(1, 'Chocolate Croissant',   'Hojaldre francés con chocolate interior premium.',                                           8,  1),
(1, 'Cinnamon Roll',         'Croissant mantequilla premium estilo europeo con canela.',                                   8,  1),
(1, 'Croissant Lounge',      'Croissant premium con salmón ahumado y queso crema ciboulette.',                            18,  1),
(1, 'Ole Croissant Lounge',  'Croissant premium con Jamón Serrano y queso crema ciboulette.',                             18,  1);

-- ── Toasts & Brunch (cat 2) ──────────────────────────────
INSERT INTO menu_items (categoria_id, nombre, descripcion, precio, disponible) VALUES
(2, 'Avocado Toast Lounge',  'Palta cremosa, huevo poche, rabanitos y microgreens sobre masa madre artesanal.',            16,  1),
(2, 'Nordic Salmon Toast',   'Salmón ahumado, queso crema de hierbas, pepino fresco y limón verde.',                      16,  1),
(2, 'Serrano Toast',         'Jamón serrano, rúcula fresca, tomates cherry confitados y aceite oliva premium.',            17,  1),
(2, 'Honey Walnut Toast',    'Nueces tostadas y reducción de aceto balsámico con miel y queso crema.',                    16,  1),
(2, 'Beetroot Garden Toast', 'Hummus de beterraga, pepino, rabanitos, tomates cherry y mix de brotes frescos.',            16,  1);

-- ── Bowls Premium (cat 3) ────────────────────────────────
INSERT INTO menu_items (categoria_id, nombre, descripcion, precio, disponible) VALUES
(3, 'Bowl Mediterráneo',     'Yogurt griego premium con berries frescos y granola.',                                       16,  1),
(3, 'Nordic Salmon Bowl',    'Bowl premium con salmón, yogurt griego y berries frescos.',                                  18,  1),
(3, 'Green Avocado Bowl',    'Bowl verde con palta, yogurt griego y berries frescos.',                                     17,  1);

-- ── Tablas & Experiencias (cat 4) ────────────────────────
INSERT INTO menu_items (categoria_id, nombre, descripcion, precio, disponible) VALUES
(4, 'Fénix Signature Board', 'Brie, havarti, jamón serrano, frutos secos, aceitunas marinadas y pita chips. Designed To Share.',    24,  1),
(4, 'Nordic Smoked Board',   'Selección premium de salmón ahumado, trucha ahumada, quesos suaves, frutos secos y crackers artesanales.',  32,  1),
(4, 'Midnight Tuna Cones',   '6 conos crispy premium con avocado, tartar de atún y semillas de sésamo.',                  38,  1);

-- ── Pâtisserie & Desserts (cat 5) ────────────────────────
INSERT INTO menu_items (categoria_id, nombre, descripcion, precio, disponible) VALUES
(5, 'Tarta Pistacho & Chocolate', 'Hojaldre francés con relleno de pistacho y chocolate interior premium.',               15,  1),
(5, 'Tarta Hojaldre Frutal',      'Hojaldre mantequilla con crema pastelera y berries frescos.',                          13,  1),
(5, 'Basque Cheesecake Fénix',    'Cheesecake estilo vasco horneado premium. Signature Dessert.',                          15,  1),
(5, 'Tiramisu Lounge',            'Tiramisú artesanal premium.',                                                           13,  1),
(5, 'Lava Cake Fénix',            'Chocolate premium con centro líquido y frutos rojos.',                                  16,  1);

-- ── Coffee & Matcha (cat 6) ──────────────────────────────
INSERT INTO menu_items (categoria_id, nombre, descripcion, precio, disponible) VALUES
(6, 'Americano',        'Espresso premium con agua filtrada.',                              4,  1),
(6, 'Espresso',         'Espresso italiano intenso.',                                       4,  1),
(6, 'Cappuccino',       'Espresso con leche texturizada y latte art.',                      6,  1),
(6, 'Latte',            'Café espresso con leche cremosa.',                                 7,  1),
(6, 'Pistachio Latte',  'Latte signature con pistacho premium.',                            9,  1),
(6, 'Vainilla Latte',   'Latte premium con vainilla suave.',                                8,  1),
(6, 'Matcha Latte',     'Matcha ceremonial japonés con leche texturizada.',                 8,  1),
(6, 'Coffee Tonic',     'Espresso premium con agua tónica y notas cítricas.',               8,  1),
(6, 'Iced Latte',       'Espresso frío con leche cremosa y hielo.',                         8,  1);

-- ── Mocktails & Refresh (cat 7) ──────────────────────────
INSERT INTO menu_items (categoria_id, nombre, descripcion, precio, disponible) VALUES
(7, 'Berry Lemonade',            'Limonada fresca con berries naturales.',                  8,  1),
(7, 'Tropical Mango Cooler',     'Mango natural, soda premium y cítricos.',                 9,  1),
(7, 'Pineapple Mint Refresher',  'Piña fresca, menta y limón verde.',                       9,  1),
(7, 'Luna Kombucha Black Ginger Hibiscus', 'Kombucha artesanal con hibiscus y ginger.',    7,  1),
(7, 'Red Bull Tropical',         'Red Bull Yellow con frutas tropicales.',                  10, 1);

-- ── Signature Cocktails (cat 8) ──────────────────────────
INSERT INTO menu_items (categoria_id, nombre, descripcion, precio, disponible) VALUES
(8, 'Espresso Martini',   'Vodka premium, espresso italiano y licor de café.',              16,  1),
(8, 'Midnight Matcha',    'Vodka premium, matcha ceremonial y perfil lounge.',              15,  1),
(8, 'Fénix Negroni',      'Gin premium, Campari y vermouth rosso.',                        17,  1),
(8, 'Aperol Spritz',      'Aperol, prosecco y soda premium.',                              14,  1),
(8, 'Passion Mojito',     'Ron blanco, maracuyá fresca, menta y soda.',                    15,  1),
(8, 'Pistachio Martini',  'Vodka premium, pistacho suave y crema ligera.',                 17,  1),
(8, 'Lavender Gin Tonic', 'Bombay Sapphire, tónica premium y lavender syrup.',             16,  1),
(8, 'Smoked Old Fashioned','Bourbon premium, bitter aromático y humo elegante.',           18,  1);

-- ── Premium Spirits (cat 9) — Vodka ──────────────────────
INSERT INTO menu_items (categoria_id, nombre, descripcion, precio, disponible) VALUES
(9, 'Absolut Blue',         'Vodka premium sueco. Served 2 oz · Short + Ice.',             12,  1),
(9, 'Stolichnaya',          'Vodka ruso premium. Served 2 oz · Short + Ice.',              12,  1),
(9, 'Grey Goose',           'Vodka francés ultra-premium. Served 2 oz · Short + Ice.',     16,  1),
-- Whiskey & Bourbon
(9, 'Jameson Irish',        'Whiskey irlandés suave. Served 2 oz · Short + Ice.',          15,  1),
(9, 'Jack Daniel''s',       'Tennessee Whiskey clásico. Served 2 oz · Short + Ice.',       14,  1),
(9, 'Maker''s Mark',        'Bourbon Kentucky premium. Served 2 oz · Short + Ice.',        15,  1),
(9, 'Bulleit Rye',          'Rye Whiskey americano especiado. Served 2 oz · Short + Ice.', 18,  1),
(9, 'Chivas Regal',         'Scotch Whisky blended premium. Served 2 oz · Short + Ice.',   18,  1),
(9, 'Johnnie Walker Black', 'Scotch Whisky 12 años. Served 2 oz · Short + Ice.',           18,  1),
(9, 'Johnnie Walker Blue',  'Scotch Whisky ultra-premium. Served 2 oz · Short + Ice.',     50,  1),
-- Tequila
(9, 'Jose Cuervo Silver',   'Tequila blanco clásico. Served 2 oz · Short + Ice.',          13,  1),
(9, 'Jose Cuervo Reposado', 'Tequila reposado clásico. Served 2 oz · Short + Ice.',        14,  1),
(9, 'Don Julio Blanco',     'Tequila blanco premium. Served 2 oz · Short + Ice.',          18,  1),
(9, 'Don Julio Reposado',   'Tequila reposado premium. Served 2 oz · Short + Ice.',        18,  1),
(9, 'Casamigos Blanco',     'Tequila blanco artesanal. Served 2 oz · Short + Ice.',        19,  1),
(9, 'Casamigos Reposado',   'Tequila reposado artesanal. Served 2 oz · Short + Ice.',      20,  1),
(9, 'Patrón Silver',        'Tequila blanco ultra-premium. Served 2 oz · Short + Ice.',    19,  1),
(9, 'Patrón Reposado',      'Tequila reposado ultra-premium. Served 2 oz · Short + Ice.',  18,  1),
-- Digestifs & Aperitifs
(9, 'Fernet Branca',        'Digestivo italiano amargo. Served 2 oz.',                     12,  1),
(9, 'Baileys',              'Licor irlandés de crema. Served 2 oz.',                       18,  1),
(9, 'Jägermeister',         'Licor de hierbas alemán. Served 2 oz.',                       12,  1),
(9, 'HPNOTIQ',              'Licor premium frutal. Served 2 oz.',                           14,  1),
-- Cognac & Brandy
(9, 'Hennessy VS',          'Cognac francés premium. Served 2 oz.',                        22,  1),
(9, 'Rémy Martin 1738',     'Cognac Accord Royal. Served 2 oz.',                           24,  1),
(9, 'Rémy Martin VSOP',     'Cognac fino de champagne. Served 2 oz.',                      22,  1),
-- Gin
(9, 'Bombay Sapphire',      'Gin London Dry premium. Served 2 oz.',                        14,  1),
(9, 'Tanqueray',            'Gin London Dry clásico. Served 2 oz.',                        13,  1),
(9, 'Hendrick''s',          'Gin escocés con pepino y pétalos de rosa. Served 2 oz.',      17,  1);

-- ── Wine Lounge (cat 10) — Vinos Chilenos ─────────────────
INSERT INTO menu_items (categoria_id, nombre, descripcion, precio, disponible) VALUES
(10, 'Viu Manent La Capilla Cabernet Sauvignon', 'Valle de Colchagua 2021. Frutos rojos maduros, grosellas y suaves toques de tabaco. Taninos sedosos. 93 Pts Tim Atkin.',        81, 1),
(10, 'Farpoint Pinot Noir',                      'Curicó Valley. Notas delicadas a frutos rojos, cerezas y suaves especias. Ligero y elegante.',                                  41, 1),
(10, 'Casas Patronales Carignan Reserva',         'Maule Valley. Frutos rojos frescos, ciruelas y flores. Fresco y jugoso, taninos maduros.',                                      61, 1),
(10, 'De Martino Sauvignon Blanc',               'Casablanca Valley. Fresco y aromático, con notas cítricas y final vibrante.',                                                   41, 1),
(10, 'Echeverría No Es Pituko Viognier',          'Curicó Valley. Floral y afrutado con gran estructura. Premium Chilean Reserve.',                                                 61, 1),
(10, 'Casas Patronales Carménère Reserva',        'Maule Valley. Frutos rojos frescos, plumas y final afrutado persistente.',                                                       56, 1);

-- ── Champagne & Sparkling (cat 11) ───────────────────────
INSERT INTO menu_items (categoria_id, nombre, descripcion, precio, disponible) VALUES
(11, 'Freixenet Carta Nevada',        'Cava español clásico. Celebrate The Night.',          40,   1),
(11, 'Freixenet Rosé / Alcohol Free', 'Cava rosé o sin alcohol. Celebrate The Night.',        40,   1),
(11, 'Mionetto Organic Prosecco',     'Prosecco orgánico italiano premium.',                  50,   1),
(11, 'Chandon Brut',                  'Espumante premium Chandon Argentina.',                 70,   1),
(11, 'Chandon Garden Spritz',         'Espumante premium Chandon con notas frutales.',        70,   1),
(11, 'Chandon Blanc de Noir',         'Espumante blanc de noir premium Chandon.',             70,   1),
(11, 'Moët Rosé Imperial Brut',       'Champagne Moët & Chandon Rosé. Luxury experience.',   210,  1),
(11, 'Dom Pérignon Experience',       'Champagne Dom Pérignon. A unique celebration experience for nights that deserve something extraordinary.',  1100, 1);

-- ── Beers & Soft Drinks (cat 12) ─────────────────────────
INSERT INTO menu_items (categoria_id, nombre, descripcion, precio, disponible) VALUES
(12, 'Corona',             'Cerveza mexicana importada.',    12, 1),
(12, 'Modelo',             'Cerveza mexicana premium.',      12, 1),
(12, 'Heineken',           'Cerveza holandesa importada.',   16, 1),
(12, 'Michelob Ultra',     'Cerveza light premium.',         16, 1),
(12, 'Corona Light',       'Cerveza mexicana light.',        16, 1),
(12, 'Coca Cola',          'Refresco clásico.',               3, 1),
(12, 'Sprite',             'Refresco de limón-lima.',         3, 1),
(12, 'Ginger Ale',         'Refresco de jengibre.',           4, 1),
(12, 'Fever Tree Tonic',   'Agua tónica premium.',            5, 1),
(12, 'Fever Tree Club Soda','Soda premium.',                  4, 1),
(12, 'Red Bull',           'Energy drink clásico.',           6, 1),
(12, 'Red Bull Yellow',    'Red Bull sabor tropical.',        6, 1);

-- ============================================================
-- FIN — Total: 12 categorías · 82 ítems
-- ============================================================


-- ============================================================
-- ARCHIVO: migrate_inventario_real.sql
-- ============================================================
-- ============================================================
--  FÉNIX COFFEE & LOUNGE — Inventario Real de Licores
--  migrate_inventario_real.sql
--  Fuente: FENIX PROVEEDORES (Google Sheets) — Hoja LICOR
--  Ejecutar DESPUÉS de schema.sql
-- ============================================================

SET NAMES utf8mb4;

-- Limpiar inventario previo de ejemplo
DELETE FROM menu_recetas;
DELETE FROM inventario;

-- ============================================================
-- VODKA
-- ============================================================
INSERT INTO inventario (nombre, categoria, tipo_unidad, unidad, capacidad_total, stock_actual, stock_minimo, porcion_std, porcion_unidad, precio_costo, proveedor, observaciones) VALUES
('Absolut Blue',    'licores', 'volumen', 'ml', 1750, 2, 1, 59, 'ml (2oz)',  29.98, 'Liquor Warehouse', 'Short + Ice · Moscow Mule'),
('Grey Goose',      'licores', 'volumen', 'ml',  750, 2, 1, 59, 'ml (2oz)',  24.98, 'Liquor Warehouse', 'Short + Ice · Ultra-premium'),
('Stolichnaya',     'licores', 'volumen', 'ml', 1750, 1, 1, 59, 'ml (2oz)',  28.98, 'Liquor Warehouse', 'Short + Ice');

-- ============================================================
-- RON
-- ============================================================
INSERT INTO inventario (nombre, categoria, tipo_unidad, unidad, capacidad_total, stock_actual, stock_minimo, porcion_std, porcion_unidad, precio_costo, proveedor, observaciones) VALUES
('Bacardi Blanco',  'licores', 'volumen', 'ml', 1750, 2, 2, 59, 'ml (2oz)', 19.98, 'Liquor Warehouse', 'Mojito / Daiquiri / Passion Mojito');

-- ============================================================
-- WHISKEY & BOURBON
-- ============================================================
INSERT INTO inventario (nombre, categoria, tipo_unidad, unidad, capacidad_total, stock_actual, stock_minimo, porcion_std, porcion_unidad, precio_costo, proveedor, observaciones) VALUES
('Bulleit Rye Whiskey',     'licores', 'volumen', 'ml',  750, 2, 1, 59, 'ml (2oz)', 29.98, 'Liquor Warehouse', 'Smoked Old Fashioned'),
('Jameson Irish',           'licores', 'volumen', 'ml', 1750, 2, 1, 59, 'ml (2oz)', 54.98, 'Liquor Warehouse', 'Short + Ice'),
('Jack Daniel''s',          'licores', 'volumen', 'ml', 1750, 2, 1, 59, 'ml (2oz)', 46.98, 'Liquor Warehouse', 'Short + Ice'),
('Maker''s Mark',           'licores', 'volumen', 'ml',  750, 1, 1, 59, 'ml (2oz)', 31.98, 'Liquor Warehouse', 'Short + Ice'),
('Johnnie Walker Black',    'licores', 'volumen', 'ml',  750, 2, 1, 59, 'ml (2oz)', 34.99, 'Liquor Warehouse', 'Short + Ice · Scotch 12 años'),
('Johnnie Walker Blue',     'licores', 'volumen', 'ml',  750, 1, 1, 59, 'ml (2oz)',  0.00, 'Liquor Warehouse', 'Pedir precio especial'),
('Chivas Regal',            'licores', 'volumen', 'ml',  750, 1, 1, 59, 'ml (2oz)',  0.00, 'Liquor Warehouse', 'Scotch blended premium');

-- ============================================================
-- GIN
-- ============================================================
INSERT INTO inventario (nombre, categoria, tipo_unidad, unidad, capacidad_total, stock_actual, stock_minimo, porcion_std, porcion_unidad, precio_costo, proveedor, observaciones) VALUES
('Bombay Sapphire',  'licores', 'volumen', 'ml', 1750, 2, 2, 59, 'ml (2oz)', 36.98, 'Liquor Warehouse', 'Lavender Gin Tonic · Fénix Negroni'),
('Tanqueray',        'licores', 'volumen', 'ml',  750, 2, 1, 59, 'ml (2oz)', 27.99, 'Liquor Warehouse', 'London Dry Clásico'),
('Hendrick''s',      'licores', 'volumen', 'ml',  750, 1, 1, 59, 'ml (2oz)', 43.99, 'Liquor Warehouse', 'Pepino y pétalos de rosa');

-- ============================================================
-- TEQUILA
-- ============================================================
INSERT INTO inventario (nombre, categoria, tipo_unidad, unidad, capacidad_total, stock_actual, stock_minimo, porcion_std, porcion_unidad, precio_costo, proveedor, observaciones) VALUES
('Jose Cuervo Silver',    'licores', 'volumen', 'ml', 1750, 2, 2, 59, 'ml (2oz)', 29.99, 'Liquor Warehouse', 'Blanco clásico'),
('Jose Cuervo Reposado',  'licores', 'volumen', 'ml', 1750, 1, 1, 59, 'ml (2oz)', 29.99, 'Liquor Warehouse', 'Reposado clásico'),
('Don Julio Blanco',      'licores', 'volumen', 'ml',  750, 1, 1, 59, 'ml (2oz)', 44.98, 'Liquor Warehouse', 'Premium blanco'),
('Don Julio Reposado',    'licores', 'volumen', 'ml',  750, 1, 1, 59, 'ml (2oz)', 44.98, 'Liquor Warehouse', 'Premium reposado'),
('Casamigos Blanco',      'licores', 'volumen', 'ml',  750, 1, 1, 59, 'ml (2oz)',  0.00, 'Liquor Warehouse', 'Pedir precio Liquor Warehouse'),
('Casamigos Reposado',    'licores', 'volumen', 'ml',  750, 1, 1, 59, 'ml (2oz)',  0.00, 'Liquor Warehouse', 'Pedir precio Liquor Warehouse'),
('Patrón Silver',         'licores', 'volumen', 'ml',  750, 1, 1, 59, 'ml (2oz)', 49.98, 'Liquor Warehouse', 'Ultra-premium blanco'),
('Patrón Reposado',       'licores', 'volumen', 'ml',  750, 1, 1, 59, 'ml (2oz)', 49.98, 'Liquor Warehouse', 'Ultra-premium reposado');

-- ============================================================
-- COGNAC & BRANDY
-- ============================================================
INSERT INTO inventario (nombre, categoria, tipo_unidad, unidad, capacidad_total, stock_actual, stock_minimo, porcion_std, porcion_unidad, precio_costo, proveedor, observaciones) VALUES
('Hennessy VS Cognac',  'licores', 'volumen', 'ml', 750, 1, 1, 59, 'ml (2oz)', 39.99, 'Liquor Warehouse', 'Cognac francés'),
('Rémy Martin 1738',    'licores', 'volumen', 'ml', 750, 1, 1, 59, 'ml (2oz)', 65.99, 'Liquor Warehouse', 'Accord Royal'),
('Rémy Martin VSOP',    'licores', 'volumen', 'ml', 750, 1, 1, 59, 'ml (2oz)',  0.00, 'Liquor Warehouse', 'Fino de champagne');

-- ============================================================
-- MIXOLOGY (Licores complementarios)
-- ============================================================
INSERT INTO inventario (nombre, categoria, tipo_unidad, unidad, capacidad_total, stock_actual, stock_minimo, porcion_std, porcion_unidad, precio_costo, proveedor, observaciones) VALUES
('Malibu',              'mixers', 'volumen', 'ml', 1750, 1, 1, 44, 'ml (1.5oz)', 30.99, 'Liquor Warehouse', 'Piña Colada / Varios'),
('Kahlua',              'mixers', 'volumen', 'ml',  750, 1, 1, 44, 'ml (1.5oz)', 28.99, 'Liquor Warehouse', 'Espresso Martini'),
('Campari',             'mixers', 'volumen', 'ml',  750, 2, 2, 44, 'ml (1.5oz)', 38.99, 'Liquor Warehouse', 'Fénix Negroni'),
('Aperol',              'mixers', 'volumen', 'ml',  750, 3, 3, 44, 'ml (1.5oz)', 29.99, 'Liquor Warehouse', 'Aperol Spritz — alta demanda'),
('Cointreau',           'mixers', 'volumen', 'ml',  750, 1, 1, 44, 'ml (1.5oz)', 35.99, 'Liquor Warehouse', 'Triple Sec premium · Margarita'),
('Disaronno',           'mixers', 'volumen', 'ml',  750, 1, 1, 44, 'ml (1.5oz)', 36.99, 'Liquor Warehouse', 'Amaretto italiano'),
('St-Germain',          'mixers', 'volumen', 'ml',  750, 1, 1, 22, 'ml (0.75oz)',34.99, 'Liquor Warehouse', 'Elderflower liqueur · garnish'),
('Chambord',            'mixers', 'volumen', 'ml',  700, 1, 1, 22, 'ml (0.75oz)',38.99, 'Liquor Warehouse', 'Licor de frambuesa negra'),
('Grand Marnier',       'mixers', 'volumen', 'ml',  750, 1, 1, 44, 'ml (1.5oz)', 39.99, 'Liquor Warehouse', 'Triple Sec premium'),
('Martini Extra Dry',   'mixers', 'volumen', 'ml', 1500, 1, 1, 44, 'ml (1.5oz)', 15.99, 'Liquor Warehouse', 'Vermouth seco'),
('DeKuyper Triple Sec', 'mixers', 'volumen', 'ml', 1750, 1, 1, 44, 'ml (1.5oz)', 13.99, 'Liquor Warehouse', 'Mixology estándar');

-- ============================================================
-- DIGESTIFS & APERITIFS
-- ============================================================
INSERT INTO inventario (nombre, categoria, tipo_unidad, unidad, capacidad_total, stock_actual, stock_minimo, porcion_std, porcion_unidad, precio_costo, proveedor, observaciones) VALUES
('Fernet Branca',  'mixers', 'volumen', 'ml', 750, 1, 1, 59, 'ml (2oz)', 31.99, 'Liquor Warehouse', 'Digestivo clásico'),
('Baileys',        'mixers', 'volumen', 'ml', 750, 1, 1, 59, 'ml (2oz)', 48.99, 'Liquor Warehouse', 'Licor de crema irlandesa'),
('Jägermeister',   'mixers', 'volumen', 'ml', 750, 1, 1, 59, 'ml (2oz)',  0.00, 'Liquor Warehouse', 'Pedir precio'),
('HPNOTIQ',        'mixers', 'volumen', 'ml', 750, 1, 1, 59, 'ml (2oz)',  0.00, 'Liquor Warehouse', 'Pedir precio');

-- ============================================================
-- CERVEZAS
-- ============================================================
INSERT INTO inventario (nombre, categoria, tipo_unidad, unidad, capacidad_total, stock_actual, stock_minimo, porcion_std, porcion_unidad, precio_costo, proveedor, observaciones) VALUES
('Corona',         'cervezas', 'volumen', 'ml', 355, 24, 12, 355, 'ml (12oz)', 1.25, 'Liquor Warehouse', '$29.98 x 24 = $1.25/unit'),
('Modelo',         'cervezas', 'volumen', 'ml', 355, 24, 12, 355, 'ml (12oz)', 1.21, 'Liquor Warehouse', '$28.98 x 24 = $1.21/unit'),
('Heineken',       'cervezas', 'volumen', 'ml', 355, 24, 12, 355, 'ml (12oz)', 1.33, 'Liquor Warehouse', '$31.99 x 24 = $1.33/unit'),
('Michelob Ultra', 'cervezas', 'volumen', 'ml', 355, 12, 6,  355, 'ml (12oz)', 0.00, 'Liquor Warehouse', 'Pedir precio'),
('Corona Light',   'cervezas', 'volumen', 'ml', 355, 12, 6,  355, 'ml (12oz)', 0.00, 'Liquor Warehouse', 'Pedir precio');

-- ============================================================
-- VINOS CHILENOS (proveedor: Grapes & Grains RI)
-- ============================================================
INSERT INTO inventario (nombre, categoria, tipo_unidad, unidad, capacidad_total, stock_actual, stock_minimo, porcion_std, porcion_unidad, precio_costo, proveedor, observaciones) VALUES
('Viu Manent La Capilla Cab. Sauv. 2021',  'vinos', 'volumen', 'ml', 750, 3, 2, 148, 'ml (5oz)', 27.00, 'Grapes & Grains RI', 'Colchagua Valley · 93 Pts Tim Atkin · Copa $16 · Botella $81'),
('Casas Patronales Carignan Reserva',       'vinos', 'volumen', 'ml', 750, 3, 2, 148, 'ml (5oz)', 19.99, 'Grapes & Grains RI', 'Maule Valley · Copa $12 · Botella $61'),
('Farpoint Pinot Noir Curicó',              'vinos', 'volumen', 'ml', 750, 3, 2, 148, 'ml (5oz)', 12.99, 'Grapes & Grains RI', 'Curicó Valley · Copa $8 · Botella $41'),
('De Martino Sauvignon Blanc Casablanca',   'vinos', 'volumen', 'ml', 750, 3, 2, 148, 'ml (5oz)', 11.99, 'Grapes & Grains RI', 'Casablanca Valley · Copa $8 · Botella $41'),
('Echeverría No Es Pituko Viognier',        'vinos', 'volumen', 'ml', 750, 3, 2, 148, 'ml (5oz)', 18.99, 'Grapes & Grains RI', 'Curicó Valley · Copa $12 · Botella $61'),
('Casas Patronales Carménère Reserva',      'vinos', 'volumen', 'ml', 750, 3, 2, 148, 'ml (5oz)', 17.99, 'Grapes & Grains RI', 'Maule Valley · Copa $11 · Botella $56');

-- ============================================================
-- ESPUMANTES & CHAMPAGNE
-- ============================================================
INSERT INTO inventario (nombre, categoria, tipo_unidad, unidad, capacidad_total, stock_actual, stock_minimo, porcion_std, porcion_unidad, precio_costo, proveedor, observaciones) VALUES
('Freixenet Carta Nevada',        'vinos', 'volumen', 'ml', 750, 3, 2, 148, 'ml (5oz)', 12.99, 'Liquor Warehouse', 'Copa $8 · Botella $40'),
('Freixenet Rosé / Sin Alcohol',  'vinos', 'volumen', 'ml', 750, 2, 2, 148, 'ml (5oz)', 12.99, 'Liquor Warehouse', 'Copa $8 · Botella $40'),
('Mionetto Organic Prosecco',     'vinos', 'volumen', 'ml', 750, 3, 2, 148, 'ml (5oz)', 15.99, 'Liquor Warehouse', 'Copa $10 · Botella $50 · Aperol Spritz'),
('Chandon Brut',                  'vinos', 'volumen', 'ml', 750, 2, 2, 148, 'ml (5oz)', 21.98, 'Liquor Warehouse', 'Copa $14 · Botella $70'),
('Chandon Garden Spritz',         'vinos', 'volumen', 'ml', 750, 2, 2, 148, 'ml (5oz)', 21.98, 'Liquor Warehouse', 'Copa $14 · Botella $70'),
('Chandon Blanc de Noir',         'vinos', 'volumen', 'ml', 750, 2, 2, 148, 'ml (5oz)', 21.98, 'Liquor Warehouse', 'Copa $14 · Botella $70'),
('Moët Rosé Imperial Brut',       'vinos', 'volumen', 'ml', 750, 2, 1, 148, 'ml (5oz)', 69.98, 'Liquor Warehouse', 'Copa $42 · Botella $210'),
('Dom Pérignon',                  'vinos', 'volumen', 'ml', 750, 1, 1, 148, 'ml (5oz)',349.99, 'Liquor Warehouse', 'Botella $1100 · Experience VIP');

-- ============================================================
-- BEBIDAS & MIXERS
-- ============================================================
INSERT INTO inventario (nombre, categoria, tipo_unidad, unidad, capacidad_total, stock_actual, stock_minimo, porcion_std, porcion_unidad, precio_costo, proveedor, observaciones) VALUES
('Coca Cola 12oz',            'mixers', 'unidad', 'unidad', 1, 24, 12, 1, 'unidad', 0.83, 'Liquor Warehouse', '$9.99/12-pack'),
('Sprite 12oz',               'mixers', 'unidad', 'unidad', 1, 24, 12, 1, 'unidad', 0.83, 'Liquor Warehouse', '$9.99/12-pack'),
('Ginger Ale 12oz',           'mixers', 'unidad', 'unidad', 1, 24, 12, 1, 'unidad', 1.29, 'Liquor Warehouse', '$15.49/12-pack'),
('Fever Tree Tonic 200ml',    'mixers', 'volumen', 'ml',  200, 48, 24, 200, 'ml',   1.46, 'Liquor Warehouse', '$34.99/24-pack · Lavender Gin Tonic'),
('Fever Tree Club Soda 200ml','mixers', 'volumen', 'ml',  200, 24, 12, 200, 'ml',   1.25, 'Liquor Warehouse', '$9.99/8-pack'),
('Red Bull 8.4oz',            'mixers', 'unidad', 'unidad', 1, 24, 12, 1, 'unidad', 2.00, 'Liquor Warehouse', 'Energizante clásico'),
('Red Bull Yellow',           'mixers', 'unidad', 'unidad', 1, 12,  6, 1, 'unidad', 2.00, 'Liquor Warehouse', 'Red Bull Tropical'),
('Luna Kombucha Black Ginger','mixers', 'volumen', 'ml',  355, 12,  6, 355, 'ml',   4.99, 'Farm Fresh RI',    'Kombucha artesanal · Mocktail');

-- ============================================================
-- INSUMOS BAKERY (de BRIDOR / Sysco)
-- ============================================================
INSERT INTO inventario (nombre, categoria, tipo_unidad, unidad, capacidad_total, stock_actual, stock_minimo, porcion_std, porcion_unidad, precio_costo, proveedor, observaciones) VALUES
('Croissants BRIDOR 68g',     'comida', 'peso', 'g', 68, 20, 10, 68, 'g/unidad', 1.97, 'BRIDOR / Sysco',       'Pre-baked · Horno 3-5 min · 36/caja $70.79'),
('Macarons pre-made 3lb',     'comida', 'peso', 'g', 1362, 5, 2, 57, 'g/unidad', 1.66, 'WebRestaurant Store', 'Gluten-free / Vegan · 24/caja $39.90');

-- ============================================================
-- FIN — Inventario real de Fénix Coffee & Lounge
-- Total aprox: 70 ítems de inventario
-- ============================================================


-- ============================================================
-- ARCHIVO: migrate_candidatos.sql
-- ============================================================
-- ============================================================
--  FÉNIX COFFEE & LOUNGE — Candidatos Reclutamiento
--  migrate_candidatos.sql
--  Fuente: RECLUTAMIENTO FENIX (Google Sheets)
--  Los candidatos se importan como usuarios con activo=0
--  (inactivos hasta ser contratados)
--  IMPORTANTE: Password temporal = 'fenix2026' (cambiar al contratar)
--  Ejecutar DESPUÉS de schema.sql
-- ============================================================

SET NAMES utf8mb4;

-- Hash bcrypt de 'fenix2026' (rounds=10)
-- Para producción, generar hash individual por usuario
SET @pwd_tmp = '$2y$10$YkXVtJk6GqB4mZ9YwLn8.OMBs4ZhwrqT8u8sFaBa0.RBKxWqBPaKi';

-- ============================================================
-- CANDIDATOS (activo = 0 = pendiente de contratación)
-- cargo se registra como nota en observaciones
-- ============================================================

INSERT INTO usuarios (nombre, email, password, rol, cargo, avatar, activo) VALUES

-- Bilingues (INGLÉS + ESPAÑOL) - mayor prioridad operacional
('Maximus Rymer',      'maximus.rymer@candidato.fenix',     @pwd_tmp, 'mesero',    'Candidato Mesero · Bilingüe · ServSafe · Food Handler · Providence',    'MR', 0),
('Dana Jackson',       'dana.jackson@candidato.fenix',      @pwd_tmp, 'bartender', 'Candidato Mesero/Bartender · Inglés · ServSafe · Food Handler · AED · Pawtucket', 'DJ', 0),
('Chanellys Cruz',     'chanellys.cruz@candidato.fenix',    @pwd_tmp, 'mesero',    'Candidato Mesero · Bilingüe · Bartender exp. · Driver Lic · Puerto Rico',  'CC', 0),
('Matthew Gomes',      'matthew.gomes@candidato.fenix',     @pwd_tmp, 'mesero',    'Candidato Mesero · Inglés/Portugués · ServSafe · Driver Lic · Taunton',   'MG', 0),
('Alexis Hamilton',    'alexis.hamilton@candidato.fenix',   @pwd_tmp, 'mesero',    'Candidato Mesero · Bilingüe · ServSafe · AED · First Aid · Providence',   'AH', 0),
('Naymarie Nichols',   'naymarie.nichols@candidato.fenix',  @pwd_tmp, 'mesero',    'Candidato Mesero · Bilingüe · Providence',                                 'NN', 0),

-- Inglés
('Grace Ford',         'grace.ford@candidato.fenix',        @pwd_tmp, 'mesero',    'Candidato Mesero · Inglés · AED · First Aid · Providence. No habla español.', 'GF', 0),
('Veronica Galligan',  'veronica.galligan@candidato.fenix', @pwd_tmp, 'mesero',    'Candidato Mesero · Inglés · Warwick',                                     'VG', 0),
('Shawn Skeffington',  'shawn.skeffington@candidato.fenix', @pwd_tmp, 'mesero',    'Candidato Mesero · Inglés · Driver Lic · Warwick',                        'SS', 0),
('Haven Barrett',      'haven.barrett@candidato.fenix',     @pwd_tmp, 'mesero',    'Candidato Mesero · Inglés · ServSafe · Food Handler · Driver Lic · Birmingham', 'HB', 0),
('Anthony Stroker',    'anthony.stroker@candidato.fenix',   @pwd_tmp, 'mesero',    'Candidato Mesero · Inglés · Driver Lic · Warwick',                        'AS', 0),
('Jadys Garcia',       'jadys.garcia@candidato.fenix',      @pwd_tmp, 'mesero',    'Candidato Mesero · Inglés · Providence',                                  'JG', 0),
('Yurian Junior',      'yurian.junior@candidato.fenix',     @pwd_tmp, 'mesero',    'Candidato Mesero · Inglés/Portugués · Pawtucket',                          'YJ', 0),

-- Español
('Humbelina Larios',   'humbelina.larios@candidato.fenix',  @pwd_tmp, 'mesero',    'Candidato Mesero · Español · ServSafe · Food Handler · Warwick',           'HL', 0),
('Eugenia Paola',      'eugenia.paola@candidato.fenix',     @pwd_tmp, 'mesero',    'Candidato Mesero · Español · Craigslist',                                  'EP', 0),
('Evasandry Serrano',  'evasandry.serrano@candidato.fenix', @pwd_tmp, 'mesero',    'Candidato Aseo · Español · Craigslist',                                    'ES', 0),
('Keyira Taylor',      'keyira.taylor@candidato.fenix',     @pwd_tmp, 'mesero',    'Candidato Mesero · Español · Providence',                                  'KT', 0),
('Crismerly Familia',  'crismerly.familia@candidato.fenix', @pwd_tmp, 'mesero',    'Candidato Mesero · Español · Providence',                                  'CF', 0),
('Emanuel Montes',     'emanuel.montes@candidato.fenix',    @pwd_tmp, 'mesero',    'Candidato Mesero · Español · Providence',                                  'EM', 0),

-- Bartender
('Aura Lopez',         'aura.lopez@candidato.fenix',        @pwd_tmp, 'bartender', 'Candidato Bartender · Español · Disponible W-S después 4pm · Providence',  'AL', 0);

-- ============================================================
-- TELÉFONOS — guardados como anotaciones (tabla anotaciones_personal)
-- Se insertan referenciando el id de cada usuario por email
-- ============================================================

INSERT INTO anotaciones_personal (usuario_id, tipo, texto, creado_por)
SELECT u.id, 'neutra',
  CONCAT('📞 Tel: ', datos.tel, ' | Medio: indeed | ', datos.obs) AS texto,
  (SELECT id FROM usuarios WHERE rol='admin' LIMIT 1) AS creado_por
FROM usuarios u
JOIN (VALUES
  ROW('grace.ford@candidato.fenix',        '401-345-6544', 'No habla español'),
  ROW('veronica.galligan@candidato.fenix', '401-226-6500', ''),
  ROW('shawn.skeffington@candidato.fenix', '508-974-7696', ''),
  ROW('haven.barrett@candidato.fenix',     '205-569-9242', ''),
  ROW('maximus.rymer@candidato.fenix',     '401-408-6507', ''),
  ROW('dana.jackson@candidato.fenix',      '857-230-3193', ''),
  ROW('anthony.stroker@candidato.fenix',   '401-439-8576', ''),
  ROW('chanellys.cruz@candidato.fenix',    '401-578-5681', 'Puerto Rico'),
  ROW('matthew.gomes@candidato.fenix',     '508-813-3629', ''),
  ROW('jadys.garcia@candidato.fenix',      '401-327-0268', ''),
  ROW('yurian.junior@candidato.fenix',     '401-389-2330', ''),
  ROW('naymarie.nichols@candidato.fenix',  '401-470-2299', ''),
  ROW('alexis.hamilton@candidato.fenix',   '401-201-7004', ''),
  ROW('humbelina.larios@candidato.fenix',  '401-595-9523', ''),
  ROW('keyira.taylor@candidato.fenix',     '401-236-8932', ''),
  ROW('crismerly.familia@candidato.fenix', '401-418-0522', ''),
  ROW('emanuel.montes@candidato.fenix',    '401-654-3337', ''),
  ROW('aura.lopez@candidato.fenix',        '617-866-0415', 'Disponible W-S after 4pm')
) AS datos(email, tel, obs) ON u.email = datos.email;

-- ============================================================
-- VERIFICACIÓN RÁPIDA
-- ============================================================
-- SELECT nombre, cargo, activo, rol FROM usuarios WHERE activo=0 ORDER BY nombre;
-- Resultado esperado: 20 candidatos inactivos
-- ============================================================
-- FIN
-- ============================================================


-- ============================================================
-- ARCHIVO: migrate_capex_real.sql
-- ============================================================
-- ============================================================
--  FÉNIX COFFEE & LOUNGE — CAPEX Ítems Reales
--  migrate_capex_real.sql
--  Fuente: FENIX PROVEEDORES + CARTA-FENIX.pdf + análisis de apertura
--  Ejecutar DESPUÉS de schema.sql
--  usuario_id = 1 (René Toro / Admin)
-- ============================================================

SET NAMES utf8mb4;

-- ============================================================
-- EQUIPAMIENTO & MOBILIARIO (WebRestaurant / Hotel Collection)
-- ============================================================
INSERT INTO capex (item, categoria, presupuesto, `real`, estado, proveedor, fecha_estimada, observaciones, usuario_id) VALUES

('Cubiertos Acopa Phoenix Gold 18/0 — Service for 12 (Case)',
 'Equipamiento Sala', 0, 0, 'pendiente',
 'WebRestaurant Store', '2026-07-01',
 'Acopa Phoenix Gold Forged Flatware Set · https://www.webstaurantstore.com/acopa-phoenix-gold-18-0-stainless-steel-forged-flatware-set-with-service-for-12-case/2678100GKIT.html · Confirmar qty necesaria para 60 pax', 1),

('Difusores de Ambiente Premium',
 'Equipamiento Ambiente', 0, 0, 'pendiente',
 'Hotel Collection', '2026-06-15',
 'Difusores aromáticos para sala, barra y baños · https://www.hotelcollection.com · Cotizar según m² del local', 1),

-- ============================================================
-- STOCK INICIAL LICORES (Liquor Warehouse)
-- Costo estimado basado en hoja LICOR — pedido inicial para apertura
-- ============================================================

('Stock Inicial — Vodka (Absolut Blue 1.75L x6 + Grey Goose 750ml x3)',
 'Inventario Licores', 270, 0, 'pendiente',
 'Liquor Warehouse', '2026-07-01',
 'Absolut Blue 1.75L x6 = $179.88 | Grey Goose 750ml x3 = $74.97 | Total est. $255', 1),

('Stock Inicial — Ron (Bacardi Blanco 1.75L x4)',
 'Inventario Licores', 100, 0, 'pendiente',
 'Liquor Warehouse', '2026-07-01',
 'Bacardi Blanco 1.75L x4 = $79.92 · Base para Passion Mojito (alta demanda)', 1),

('Stock Inicial — Whiskey & Bourbon (Jameson + Jack Daniel''s + Bulleit)',
 'Inventario Licores', 350, 0, 'pendiente',
 'Liquor Warehouse', '2026-07-01',
 'Jameson 1.75L x2=$109.96 | JD 1.75L x2=$93.96 | Bulleit 750ml x2=$59.96 | Maker''s x1=$31.98 | Total est. $296', 1),

('Stock Inicial — Gin (Bombay 1.75L x2 + Tanqueray + Hendrick''s)',
 'Inventario Licores', 200, 0, 'pendiente',
 'Liquor Warehouse', '2026-07-01',
 'Bombay 1.75L x2=$73.96 | Tanqueray 750ml x2=$55.98 | Hendrick''s 750ml x1=$43.99 | Total est. $174', 1),

('Stock Inicial — Tequila (Jose Cuervo + Don Julio + Patrón)',
 'Inventario Licores', 380, 0, 'pendiente',
 'Liquor Warehouse', '2026-07-01',
 'JC Silver 1.75L x2=$59.98 | JC Rep. 1.75L x1=$29.99 | Don Julio B. x1=$44.98 | Don Julio R. x1=$44.98 | Patron S. x1=$49.98 | Total est. $230', 1),

('Stock Inicial — Mixology (Aperol + Campari + Kahlua + Cointreau)',
 'Inventario Licores', 280, 0, 'pendiente',
 'Liquor Warehouse', '2026-07-01',
 'Aperol 750ml x3=$89.97 | Campari x2=$77.98 | Kahlua x1=$28.99 | Cointreau x1=$35.99 | St-Germain x1=$34.99 | Total est. $268', 1),

('Stock Inicial — Cognac & Digestivos (Hennessy + Fernet + Baileys)',
 'Inventario Licores', 220, 0, 'pendiente',
 'Liquor Warehouse', '2026-07-01',
 'Hennessy VS x1=$39.99 | Rémy 1738 x1=$65.99 | Fernet x1=$31.99 | Baileys x1=$48.99 | Total est. $187', 1),

-- ============================================================
-- STOCK INICIAL VINOS & ESPUMANTES (Grapes & Grains RI)
-- ============================================================

('Stock Inicial — Vinos Chilenos (6 etiquetas × 3 botellas c/u)',
 'Inventario Vinos', 320, 0, 'pendiente',
 'Grapes & Grains RI', '2026-07-01',
 'Viu Manent x3=$81 | Farpoint x3=$38.97 | Casas Pat. Carignan x3=$59.97 | De Martino x3=$35.97 | Echeverría x3=$56.97 | Carménère x3=$53.97 | Total est. $327 | Web: grapesandgrainsri.com', 1),

('Stock Inicial — Espumantes (Freixenet + Mionetto + Chandon)',
 'Inventario Vinos', 400, 0, 'pendiente',
 'Liquor Warehouse', '2026-07-01',
 'Freixenet Nevada x3=$38.97 | Freixenet Rosé x3=$38.97 | Mionetto x3=$47.97 | Chandon Brut x4=$87.92 | Chandon GS x2=$43.96 | Total est. $258', 1),

('Stock Inicial — Champagne VIP (Moët Rosé x2 + Dom Pérignon x1)',
 'Inventario Vinos', 490, 0, 'pendiente',
 'Liquor Warehouse', '2026-07-01',
 'Moët Rosé Imperial Brut x2=$139.96 | Dom Pérignon x1=$349.99 | Total est. $490 · Solo para eventos VIP especiales', 1),

-- ============================================================
-- STOCK INICIAL CERVEZAS & BEBIDAS
-- ============================================================

('Stock Inicial — Cervezas Importadas (Corona + Modelo + Heineken)',
 'Inventario Bebidas', 275, 0, 'pendiente',
 'Liquor Warehouse', '2026-07-01',
 'Corona 24pk x3=$89.94 | Modelo 24pk x3=$86.94 | Heineken 24pk x2=$63.98 | Total est. $241', 1),

('Stock Inicial — Mixers & Bebidas (Fever Tree + Coca Cola + Red Bull)',
 'Inventario Bebidas', 180, 0, 'pendiente',
 'Liquor Warehouse', '2026-07-01',
 'Fever Tree Tonic 24pk x3=$104.97 | Fever Tree Soda x2=$19.98 | Coca Cola 12pk x2=$19.98 | Red Bull x24=$48 | Total est. $193', 1),

-- ============================================================
-- PANADERÍA & BAKERY (BRIDOR via Sysco)
-- ============================================================

('Pedido Inicial BRIDOR — Croissants y Panadería',
 'Inventario Alimentos', 600, 0, 'pendiente',
 'BRIDOR / Sysco', '2026-07-01',
 'Croissants 68g x4 cajas (20 un c/u)=$80 | Bridor Ready x4 cajas (36 un c/u)=$283.16 | Macarons x2 cajas (24 un c/u)=$79.80 | Total est. $443 | Code Bridor Ready: 400015887588 | Horno 3-5 min', 1),

-- ============================================================
-- PROVEEDORES FRESCOS — Primera orden de apertura
-- ============================================================

('Primera Orden — Farm Fresh Rhode Island (Frui & Veg)',
 'Inventario Alimentos', 300, 0, 'pendiente',
 'Farm Fresh Rhode Island', '2026-07-01',
 'Palta, masa madre, microgreens, rabanitos, pepino, berries para bowls y toasts · info@farmfreshri.org · farmfreshri.org', 1),

('Primera Orden — Narragansett Creamery (Quesos)',
 'Inventario Alimentos', 200, 0, 'pendiente',
 'Narragansett Creamery', '2026-07-01',
 'Queso crema, Brie, Havarti para tablas y croissants · info@narragansettcreamery.com · 50 Sims Ave, Providence', 1),

('Primera Orden — Seven Stars Bakery (Pan artesanal)',
 'Inventario Alimentos', 150, 0, 'pendiente',
 'Seven Stars Bakery', '2026-07-01',
 'Masa madre artesanal para todos los Toasts (Avocado Toast, Nordic Salmon, Serrano, etc.) · 820 Hope St, Providence · 24 hrs', 1),

('Primera Orden — Luna Kombucha (Farm Fresh RI)',
 'Inventario Bebidas', 120, 0, 'pendiente',
 'Luna Kombucha / Farm Fresh RI', '2026-07-01',
 'Black Ginger Hibiscus 12oz · $4.99/unit · Pedido mensual · Vida útil 90 días', 1),

-- ============================================================
-- LICORES PREMIUM VIP (para eventos especiales)
-- ============================================================

('Stock Premium — Johnnie Walker Blue + Casamigos + Patrón',
 'Inventario Licores', 350, 0, 'pendiente',
 'Liquor Warehouse', '2026-07-15',
 'JW Blue 750ml x1 + Casamigos Blanco x1 + Casamigos Rep. x1 + Patrón Reposado x1 · Para experiencia VIP y spirits premium · Total est. $200-350', 1);

-- ============================================================
-- RESUMEN CAPEX INICIAL ESTIMADO
-- ============================================================
-- Equipamiento Sala/Ambiente:    ~$500–800
-- Stock Licores (apertura):      ~$1,900
-- Stock Vinos & Espumantes:      ~$1,080
-- Stock Cervezas & Bebidas:      ~$435
-- Stock Alimentos (apertura):    ~$1,270
-- Stock Premium VIP:             ~$350
-- TOTAL ESTIMADO APERTURA:       ~$5,535–6,000
-- ============================================================


-- ============================================================
-- ARCHIVO: migrate_gastos_campos.sql
-- ============================================================
-- ============================================================
--  FÉNIX BAR LOUNGE — Migración: campos adicionales en finanzas_egresos
--  Archivo: sql/migrate_gastos_campos.sql
--  Ejecutar UNA SOLA VEZ contra db_fenix_bar
--  Fecha: 2026-04-01
-- ============================================================

-- 1. Agregar columna proveedor (después de descripcion)
ALTER TABLE `finanzas_egresos`
  ADD COLUMN `proveedor` VARCHAR(150) DEFAULT NULL AFTER `descripcion`;

-- 2. Agregar columna metodo_pago (después de monto)
ALTER TABLE `finanzas_egresos`
  ADD COLUMN `metodo_pago` ENUM('efectivo','tarjeta','transferencia','cheque') DEFAULT 'transferencia' AFTER `monto`;

-- 3. Agregar columna observaciones (después de estado)
ALTER TABLE `finanzas_egresos`
  ADD COLUMN `observaciones` TEXT DEFAULT NULL AFTER `estado`;

-- 4. Ampliar ENUM de categoria para incluir 'licencias'
ALTER TABLE `finanzas_egresos`
  MODIFY COLUMN `categoria`
    ENUM('arriendo','nomina','proveedores','servicios','marketing','mantencion','licencias','otros')
    NOT NULL DEFAULT 'otros';

-- 5. Ampliar ENUM de estado para incluir 'recurrente' como alias visual
--    (Nota: 'Recurrente' se maneja con recurrente=1, estado='pendiente' en la lógica)
--    No se modifica estado para mantener compatibilidad con finanzas.php

-- ============================================================
-- VERIFICACIÓN post-ejecución:
-- DESCRIBE finanzas_egresos;
-- ============================================================


SET FOREIGN_KEY_CHECKS = 1;

-- FIN DEPLOY — FÉNIX COFFEE & LOUNGE 2026
