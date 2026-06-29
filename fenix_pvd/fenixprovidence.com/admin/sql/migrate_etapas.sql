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
