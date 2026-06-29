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
