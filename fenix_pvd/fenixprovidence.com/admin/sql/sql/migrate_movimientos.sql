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
