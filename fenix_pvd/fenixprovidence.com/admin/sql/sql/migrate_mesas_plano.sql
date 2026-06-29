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
