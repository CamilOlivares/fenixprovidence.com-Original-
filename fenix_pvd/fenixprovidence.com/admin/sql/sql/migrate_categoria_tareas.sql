-- ============================================================
--  MIGRACIÓN: Columna categoría en tareas
--  Ejecutar UNA sola vez
-- ============================================================
ALTER TABLE tareas
  ADD COLUMN IF NOT EXISTS categoria VARCHAR(80) DEFAULT NULL AFTER etapa_id;

ALTER TABLE tareas
  ADD INDEX IF NOT EXISTS idx_categoria (categoria);
