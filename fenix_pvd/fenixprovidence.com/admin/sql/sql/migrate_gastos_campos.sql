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
