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
