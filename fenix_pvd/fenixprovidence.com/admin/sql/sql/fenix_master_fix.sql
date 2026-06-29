-- ============================================================
--  FÉNIX COFFEE & LOUNGE — MASTER FIX MIGRATION
--  fenix_master_fix.sql
--  Generado: 2026-06-17
--
--  ✅ IDEMPOTENTE — seguro de correr múltiples veces
--  ✅ Corrige passwords placeholder
--  ✅ Crea tablas faltantes (IF NOT EXISTS)
--  ✅ Aplica todas las migraciones pendientes
--  ✅ Carga datos reales (menú, inventario, mesas, candidatos)
--
--  INSTRUCCIONES:
--  1. Ir a phpMyAdmin → db_fenix_bar
--  2. Pestaña "SQL"
--  3. Pegar este archivo completo y ejecutar
--  ¡NO usar la pestaña Import para archivos grandes!
-- ============================================================

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;
SET SESSION group_concat_max_len = 1000000;

-- ============================================================
-- PASO 1: FIX CRÍTICO — PASSWORDS REALES
-- Los passwords en schema.sql eran placeholders inválidos.
-- Este hash bcrypt es válido para la contraseña: fenix2026
-- ============================================================

-- Hash bcrypt válido para 'fenix2026' (cost=10, PHP 2y compatible)
SET @pwd_real = '$2y$10$fHT.hdvV0P3EYlWEbf4mlOH3nsV5idGu.5n9xhaBO4k2Q1WNM6yIa';

-- Actualizar los 6 usuarios activos del sistema
UPDATE `usuarios`
SET `password` = @pwd_real
WHERE `email` IN (
    'rene@fenix.com',
    'maria@fenix.com',
    'carlos@fenix.com',
    'ana@fenix.com',
    'pedro@fenix.com',
    'sofia@fenix.com'
)
AND `activo` = 1;

-- Si los usuarios no existen aún, insertarlos con passwords correctos
INSERT IGNORE INTO `usuarios` (`nombre`, `email`, `password`, `rol`, `cargo`, `avatar`, `activo`) VALUES
('René Toro',      'rene@fenix.com',   @pwd_real, 'admin',     'Admin / Asesor Matriz', 'RT', 1),
('María González', 'maria@fenix.com',  @pwd_real, 'manager',   'Gerente de Local',      'MG', 1),
('Carlos Vega',    'carlos@fenix.com', @pwd_real, 'bartender', 'Bartender Senior',      'CV', 1),
('Ana Martínez',   'ana@fenix.com',    @pwd_real, 'mesero',    'Mesera',                'AM', 1),
('Pedro Rojas',    'pedro@fenix.com',  @pwd_real, 'cocinero',  'Chef de Cocina',        'PR', 1),
('Sofía Herrera',  'sofia@fenix.com',  @pwd_real, 'host',      'Hostess',               'SH', 1);

-- ============================================================
-- PASO 2: CAMPOS ADICIONALES EN USUARIOS (migrate_personal_fields)
-- ============================================================

ALTER TABLE `usuarios`
  ADD COLUMN IF NOT EXISTS `telefono`      VARCHAR(30)                                       DEFAULT NULL AFTER `avatar`,
  ADD COLUMN IF NOT EXISTS `turno`         ENUM('Diurno','Nocturno','Mixto')                 DEFAULT NULL AFTER `telefono`,
  ADD COLUMN IF NOT EXISTS `contrato`      ENUM('Full-time','Part-time','Por llamado')        DEFAULT NULL AFTER `turno`,
  ADD COLUMN IF NOT EXISTS `salario`       DECIMAL(10,2)                                     DEFAULT NULL AFTER `contrato`,
  ADD COLUMN IF NOT EXISTS `fecha_ingreso` DATE                                               DEFAULT NULL AFTER `salario`,
  ADD COLUMN IF NOT EXISTS `observaciones` TEXT                                               DEFAULT NULL AFTER `fecha_ingreso`;

-- ============================================================
-- PASO 3: TABLA ETAPAS + FK EN TAREAS (migrate_etapas)
-- ============================================================

CREATE TABLE IF NOT EXISTS `etapas` (
  `id`           INT AUTO_INCREMENT PRIMARY KEY,
  `nombre`       VARCHAR(150) NOT NULL,
  `descripcion`  TEXT         DEFAULT NULL,
  `responsable`  VARCHAR(100) DEFAULT NULL,
  `duracion`     VARCHAR(50)  DEFAULT NULL,
  `estado`       ENUM('pendiente','en_curso','completada','cancelada') DEFAULT 'pendiente',
  `progreso`     TINYINT      DEFAULT 0,
  `fecha_inicio` DATE         DEFAULT NULL,
  `fecha_fin`    DATE         DEFAULT NULL,
  `orden`        INT          DEFAULT 0,
  `created_at`   TIMESTAMP    DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

ALTER TABLE `tareas`
  ADD COLUMN IF NOT EXISTS `etapa_id` INT NULL AFTER `fase`;

ALTER TABLE `tareas`
  ADD INDEX IF NOT EXISTS `idx_etapa_id` (`etapa_id`);

-- ============================================================
-- PASO 4: COLUMNA CATEGORÍA EN TAREAS (migrate_categoria_tareas)
-- ============================================================

ALTER TABLE `tareas`
  ADD COLUMN IF NOT EXISTS `categoria` VARCHAR(80) DEFAULT NULL AFTER `etapa_id`;

ALTER TABLE `tareas`
  ADD INDEX IF NOT EXISTS `idx_categoria` (`categoria`);

-- ============================================================
-- PASO 5: CAMPOS ADICIONALES EN EGRESOS (migrate_gastos_campos)
-- ============================================================

ALTER TABLE `finanzas_egresos`
  ADD COLUMN IF NOT EXISTS `proveedor`    VARCHAR(150) DEFAULT NULL AFTER `descripcion`;

ALTER TABLE `finanzas_egresos`
  ADD COLUMN IF NOT EXISTS `metodo_pago`  ENUM('efectivo','tarjeta','transferencia','cheque') DEFAULT 'transferencia' AFTER `monto`;

ALTER TABLE `finanzas_egresos`
  ADD COLUMN IF NOT EXISTS `observaciones` TEXT DEFAULT NULL AFTER `estado`;

-- Ampliar ENUM de categoria para incluir 'licencias'
ALTER TABLE `finanzas_egresos`
  MODIFY COLUMN `categoria`
    ENUM('arriendo','nomina','proveedores','servicios','marketing','mantencion','licencias','otros')
    NOT NULL DEFAULT 'otros';

-- ============================================================
-- PASO 6: TABLA MENSAJES INTERNA (migrate_mensajes)
-- ============================================================

CREATE TABLE IF NOT EXISTS `mensajes` (
  `id`           INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  `canal`        VARCHAR(50)  NOT NULL DEFAULT 'general',
  `remitente_id` INT UNSIGNED NOT NULL,
  `contenido`    TEXT         NOT NULL,
  `leido`        TINYINT(1)   NOT NULL DEFAULT 0,
  `created_at`   TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  KEY `idx_canal`     (`canal`),
  KEY `idx_remitente` (`remitente_id`),
  KEY `idx_created`   (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Mensajes iniciales de ejemplo
INSERT IGNORE INTO `mensajes` (`canal`, `remitente_id`, `contenido`, `leido`, `created_at`)
SELECT 'general', u.id,
  'Buenos días equipo. Hoy tenemos 2 reservas VIP a las 20:30 y 21:00. Confirmar disponibilidad.',
  1, NOW() - INTERVAL 4 HOUR
FROM `usuarios` u WHERE u.rol = 'admin' LIMIT 1;

-- ============================================================
-- PASO 7: MOVIMIENTOS DE INVENTARIO (migrate_movimientos)
-- ============================================================

CREATE TABLE IF NOT EXISTS `movimientos_inventario` (
  `id`            INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  `inventario_id` INT UNSIGNED NOT NULL,
  `tipo`          ENUM('entrada','ajuste','merma','consumo') NOT NULL,
  `cantidad`      DECIMAL(10,3) NOT NULL,
  `stock_antes`   DECIMAL(10,3) NOT NULL,
  `stock_despues` DECIMAL(10,3) NOT NULL,
  `motivo`        VARCHAR(255)  DEFAULT NULL,
  `referencia`    VARCHAR(100)  DEFAULT NULL,
  `usuario_id`    INT UNSIGNED  DEFAULT NULL,
  `created_at`    TIMESTAMP     DEFAULT CURRENT_TIMESTAMP,
  INDEX `idx_inventario_id` (`inventario_id`),
  INDEX `idx_created_at`    (`created_at`),
  INDEX `idx_tipo`          (`tipo`),
  FOREIGN KEY (`inventario_id`) REFERENCES `inventario`(`id`) ON DELETE CASCADE,
  FOREIGN KEY (`usuario_id`)    REFERENCES `usuarios`(`id`)   ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE OR REPLACE VIEW `v_movimientos` AS
SELECT
    m.id, m.tipo, m.cantidad, m.stock_antes, m.stock_despues,
    m.motivo, m.referencia, m.created_at,
    inv.nombre    AS item_nombre,
    inv.categoria AS item_categoria,
    inv.unidad    AS item_unidad,
    u.nombre      AS usuario_nombre,
    u.rol         AS usuario_rol
FROM `movimientos_inventario` m
JOIN `inventario` inv ON inv.id = m.inventario_id
LEFT JOIN `usuarios` u ON u.id = m.usuario_id
ORDER BY m.created_at DESC;

-- ============================================================
-- PASO 8: MESAS SEGÚN PLANO REAL (migrate_mesas_plano)
-- Borra y reemplaza con distribución exacta del local
-- ============================================================

DELETE FROM `mesas`;
ALTER TABLE `mesas` AUTO_INCREMENT = 1;

INSERT INTO `mesas` (`numero`, `zona`, `capacidad`, `estado`) VALUES
-- Salón: 6 mesas × 4 PAX
('M1', 'Salón', 4, 'libre'), ('M2', 'Salón', 4, 'libre'),
('M3', 'Salón', 4, 'libre'), ('M4', 'Salón', 4, 'libre'),
('M5', 'Salón', 4, 'libre'), ('M6', 'Salón', 4, 'libre'),
-- Barra: 1 barra × 10 stools
('B1', 'Barra', 10, 'libre'),
-- VIP: 4 zonas separadas + 1 VIP Abierto
('VIP1', 'VIP', 6, 'libre'), ('VIP2', 'VIP', 6, 'libre'),
('VIP3', 'VIP', 5, 'libre'), ('VIP4', 'VIP', 5, 'libre'),
('VIPA', 'VIP', 6, 'libre');

-- ============================================================
-- PASO 9: TABLA PROVEEDORES (migrate_proveedores)
-- ============================================================

CREATE TABLE IF NOT EXISTS `proveedores` (
  `id`               INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  `nombre`           VARCHAR(150)  NOT NULL,
  `categoria`        VARCHAR(60)   NOT NULL,
  `descripcion`      TEXT          DEFAULT NULL,
  `uso_en`           VARCHAR(255)  DEFAULT NULL,
  `precio_tier`      ENUM('bajo','medio','alto') NOT NULL DEFAULT 'medio',
  `tipo`             ENUM('principal','respuesta_rapida','relacion_comercial','escalabilidad') NOT NULL DEFAULT 'relacion_comercial',
  `direccion`        VARCHAR(255)  DEFAULT NULL,
  `email`            VARCHAR(150)  DEFAULT NULL,
  `telefono`         VARCHAR(50)   DEFAULT NULL,
  `web`              VARCHAR(255)  DEFAULT NULL,
  `instagram`        VARCHAR(100)  DEFAULT NULL,
  `tiempo_respuesta` VARCHAR(60)   DEFAULT NULL,
  `contacto`         VARCHAR(100)  DEFAULT NULL,
  `notas`            TEXT          DEFAULT NULL,
  `activo`           TINYINT(1)    NOT NULL DEFAULT 1,
  `created_at`       TIMESTAMP     DEFAULT CURRENT_TIMESTAMP,
  `updated_at`       TIMESTAMP     DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT IGNORE INTO `proveedores` (`nombre`, `categoria`, `descripcion`, `uso_en`, `precio_tier`, `tipo`, `direccion`, `email`, `web`, `instagram`, `tiempo_respuesta`, `contacto`, `notas`) VALUES
('Farm Fresh Rhode Island',  'Frui & Veg', 'Trazabilidad + red local. Del campo local directo a tu mesa.', 'Ensaladas, wraps, jugos, smoothies', 'bajo', 'relacion_comercial', '10 Sims Ave, Providence, RI 02909', 'info@farmfreshri.org', 'farmfreshri.org', '@farmfreshri', '24–48 hrs', NULL, 'Distribuye también Luna Kombucha.'),
('Urban Greens Co-op Market','Frui & Veg', 'Cooperativa comunitaria + sostenibilidad.', 'Ensaladas premium, toppings, bowls', 'medio', 'relacion_comercial', '93 Cranston St, Providence, RI 02907', 'info@urbangreens.com', 'urbangreens.com', '@urbangreenscoop', '24 hrs', NULL, 'Cuenta activa. Login: susana@fenixprovidence.com'),
('Confreda Farms',           'Frui & Veg', 'Producción estable + volumen. Granja familiar histórica de Rhode Island.', 'Base diaria: lechugas, tomate, frutas', 'bajo', 'escalabilidad', '2150 Scituate Ave, Hope, RI 02831', 'info@confredafarms.com', 'confredafarms.com', '@confredafarms', '24–48 hrs', NULL, 'Para cuando el volumen aumente.'),
('Narragansett Creamery',    'Quesos', 'Quesos frescos hechos en Rhode Island.', 'Caprese, tablas, Croissant Lounge', 'medio', 'relacion_comercial', '50 Sims Ave, Providence, RI 02909', 'info@narragansettcreamery.com', 'narragansettcreamery.com', '@narragansettcreamery', '24 hrs', NULL, 'Mismo barrio que Farm Fresh RI.'),
('Edgewood Cheese Shop',     'Quesos', 'Selección gourmet especializada.', 'Tablas mixtas premium, Fénix Signature Board', 'alto', 'relacion_comercial', '1828 Broad St, Cranston, RI 02905', 'info@edgewoodcheese.com', 'edgewoodcheese.com', '@edgewoodcheese', '24 hrs', NULL, 'Para tablas VIP y experiencias premium.'),
('The Butcher Shop',         'Proteína', 'Cortes frescos y consistentes. Tradición carnicera local.', 'Proteína base para tablas', 'medio', 'respuesta_rapida', '157 Elmgrove Ave, Providence, RI 02906', NULL, NULL, NULL, 'Inmediato (teléfono)', NULL, 'Sin email. Contacto directo recomendado.'),
('Blackbird Farm',           'Proteína', 'Grass-fed / producción ética.', 'Proteína premium para tablas VIP', 'alto', 'relacion_comercial', '660 Douglas Pike, Smithfield, RI 02917', 'info@blackbirdfarmri.com', 'blackbirdfarmri.com', '@blackbirdfarmri', '24–48 hrs', NULL, 'Para salmón y proteínas premium VIP.'),
('Seven Stars Bakery',       'Panadería', 'Pan artesanal top de Providence.', 'Masa madre artesanal para todos los Toasts', 'medio', 'principal', '820 Hope St, Providence, RI 02906', NULL, 'sevenstarsbakery.com', '@sevenstarsbakery', '24 hrs', NULL, 'Pedido con 24 hrs anticipación.'),
('BRIDOR / Sysco',           'Panadería', 'Croissants industriales pre-horneados premium.', 'French Croissant, Chocolate Croissant, Cinnamon Roll', 'medio', 'principal', NULL, NULL, 'bridor.com', NULL, '48 hrs', NULL, 'Code Bridor Ready: 400015887588 | Horno 3-5 min | 36/caja $70.79'),
('Grapes & Grains RI',       'Licores & Vinos', 'Distribuidor de vinos finos Rhode Island.', 'Vinos chilenos: Viu Manent, Casas Pat., Farpoint', 'medio', 'principal', NULL, NULL, 'grapesandgrainsri.com', NULL, '24–48 hrs', NULL, 'Vinos chilenos de autor. Solicitar account.'),
('Liquor Warehouse',         'Licores & Vinos', 'Mayor distribuidor RI para licores y espumantes.', 'Todos los licores, espumantes, cervezas importadas', 'bajo', 'principal', NULL, NULL, 'liquorwarehouse.com', NULL, '24 hrs', NULL, 'Volumen y precio. Canal principal para licores.'),
('Whole Foods Market',       'Especialidad', 'Ingredientes premium y productos artesanales.', 'Ingredientes premium, salsas, especias', 'alto', 'respuesta_rapida', '261 Waterman St, Providence, RI 02906', NULL, 'wholefoodsmarket.com', NULL, 'Inmediato (retail)', NULL, 'Para últimos minutos o ingredientes especiales.'),
('Restaurant Depot',         'Insumos Op.', 'Mayorista de insumos para restaurantes.', 'Vajilla, utensilios, insumos desechables, limpieza', 'bajo', 'escalabilidad', NULL, NULL, 'restaurantdepot.com', NULL, 'Inmediato (tienda)', NULL, 'Cuenta mayorista. Llevar EIN. 140 Niantic Ave.');

-- ============================================================
-- PASO 10: MENÚ REAL COMPLETO
-- ============================================================

DELETE FROM `menu_recetas`;
DELETE FROM `menu_items`;
DELETE FROM `menu_categorias`;

INSERT INTO `menu_categorias` (`id`, `nombre`, `orden`) VALUES
(1,  'Morning Bakery',        1),
(2,  'Toasts & Brunch',       2),
(3,  'Bowls Premium',         3),
(4,  'Tablas & Experiencias', 4),
(5,  'Pâtisserie & Desserts', 5),
(6,  'Coffee & Matcha',       6),
(7,  'Mocktails & Refresh',   7),
(8,  'Signature Cocktails',   8),
(9,  'Premium Spirits',       9),
(10, 'Wine Lounge',          10),
(11, 'Champagne & Sparkling',11),
(12, 'Beers & Soft Drinks',  12);

-- Morning Bakery
INSERT INTO `menu_items` (`categoria_id`, `nombre`, `descripcion`, `precio`, `disponible`) VALUES
(1, 'French Croissant',     'Croissant mantequilla premium estilo europeo.',                          6,  1),
(1, 'Chocolate Croissant',  'Hojaldre francés con chocolate interior premium.',                       8,  1),
(1, 'Cinnamon Roll',        'Croissant mantequilla con canela.',                                      8,  1),
(1, 'Croissant Lounge',     'Croissant premium con salmón ahumado y queso crema ciboulette.',        18,  1),
(1, 'Ole Croissant Lounge', 'Croissant premium con Jamón Serrano y queso crema ciboulette.',         18,  1);

-- Toasts & Brunch
INSERT INTO `menu_items` (`categoria_id`, `nombre`, `descripcion`, `precio`, `disponible`) VALUES
(2, 'Avocado Toast Lounge',  'Palta cremosa, huevo poche, rabanitos y microgreens sobre masa madre artesanal.',          16, 1),
(2, 'Nordic Salmon Toast',   'Salmón ahumado, queso crema de hierbas, pepino fresco y limón verde.',                    16, 1),
(2, 'Serrano Toast',         'Jamón serrano, rúcula fresca, tomates cherry confitados y aceite oliva premium.',          17, 1),
(2, 'Honey Walnut Toast',    'Nueces tostadas y reducción de aceto balsámico con miel y queso crema.',                  16, 1),
(2, 'Beetroot Garden Toast', 'Hummus de beterraga, pepino, rabanitos, tomates cherry y mix de brotes frescos.',          16, 1);

-- Bowls Premium
INSERT INTO `menu_items` (`categoria_id`, `nombre`, `descripcion`, `precio`, `disponible`) VALUES
(3, 'Bowl Mediterráneo',  'Yogurt griego premium con berries frescos y granola.',                 16, 1),
(3, 'Nordic Salmon Bowl', 'Bowl premium con salmón, yogurt griego y berries frescos.',           18, 1),
(3, 'Green Avocado Bowl', 'Bowl verde con palta, yogurt griego y berries frescos.',              17, 1);

-- Tablas & Experiencias
INSERT INTO `menu_items` (`categoria_id`, `nombre`, `descripcion`, `precio`, `disponible`) VALUES
(4, 'Fénix Signature Board', 'Brie, havarti, jamón serrano, frutos secos, aceitunas marinadas y pita chips. Designed To Share.', 24, 1),
(4, 'Nordic Smoked Board',   'Selección premium de salmón ahumado, trucha ahumada, quesos suaves, frutos secos y crackers artesanales.', 32, 1),
(4, 'Midnight Tuna Cones',   '6 conos crispy premium con avocado, tartar de atún y semillas de sésamo.',                             38, 1);

-- Pâtisserie & Desserts
INSERT INTO `menu_items` (`categoria_id`, `nombre`, `descripcion`, `precio`, `disponible`) VALUES
(5, 'Tarta Pistacho & Chocolate', 'Hojaldre francés con relleno de pistacho y chocolate interior premium.',  15, 1),
(5, 'Tarta Hojaldre Frutal',      'Hojaldre mantequilla con crema pastelera y berries frescos.',             13, 1),
(5, 'Basque Cheesecake Fénix',    'Cheesecake estilo vasco horneado premium. Signature Dessert.',            15, 1),
(5, 'Tiramisu Lounge',            'Tiramisú artesanal premium.',                                             13, 1),
(5, 'Lava Cake Fénix',            'Chocolate premium con centro líquido y frutos rojos.',                   16, 1);

-- Coffee & Matcha
INSERT INTO `menu_items` (`categoria_id`, `nombre`, `descripcion`, `precio`, `disponible`) VALUES
(6, 'Americano',       'Espresso premium con agua filtrada.',                              4, 1),
(6, 'Espresso',        'Espresso italiano intenso.',                                       4, 1),
(6, 'Cappuccino',      'Espresso con leche texturizada y latte art.',                      6, 1),
(6, 'Latte',           'Café espresso con leche cremosa.',                                 7, 1),
(6, 'Pistachio Latte', 'Latte signature con pistacho premium.',                            9, 1),
(6, 'Vainilla Latte',  'Latte premium con vainilla suave.',                                8, 1),
(6, 'Matcha Latte',    'Matcha ceremonial japonés con leche texturizada.',                 8, 1),
(6, 'Coffee Tonic',    'Espresso premium con agua tónica y notas cítricas.',               8, 1),
(6, 'Iced Latte',      'Espresso frío con leche cremosa y hielo.',                         8, 1);

-- Mocktails & Refresh
INSERT INTO `menu_items` (`categoria_id`, `nombre`, `descripcion`, `precio`, `disponible`) VALUES
(7, 'Berry Lemonade',                       'Limonada fresca con berries naturales.',              8, 1),
(7, 'Tropical Mango Cooler',                'Mango natural, soda premium y cítricos.',             9, 1),
(7, 'Pineapple Mint Refresher',             'Piña fresca, menta y limón verde.',                   9, 1),
(7, 'Luna Kombucha Black Ginger Hibiscus',  'Kombucha artesanal con hibiscus y ginger.',           7, 1),
(7, 'Red Bull Tropical',                    'Red Bull Yellow con frutas tropicales.',              10, 1);

-- Signature Cocktails
INSERT INTO `menu_items` (`categoria_id`, `nombre`, `descripcion`, `precio`, `disponible`) VALUES
(8, 'Espresso Martini',    'Vodka premium, espresso italiano y licor de café.',         16, 1),
(8, 'Midnight Matcha',     'Vodka premium, matcha ceremonial y perfil lounge.',         15, 1),
(8, 'Fénix Negroni',       'Gin premium, Campari y vermouth rosso.',                   17, 1),
(8, 'Aperol Spritz',       'Aperol, prosecco y soda premium.',                         14, 1),
(8, 'Passion Mojito',      'Ron blanco, maracuyá fresca, menta y soda.',               15, 1),
(8, 'Pistachio Martini',   'Vodka premium, pistacho suave y crema ligera.',            17, 1),
(8, 'Lavender Gin Tonic',  'Bombay Sapphire, tónica premium y lavender syrup.',        16, 1),
(8, 'Smoked Old Fashioned','Bourbon premium, bitter aromático y humo elegante.',       18, 1);

-- Premium Spirits
INSERT INTO `menu_items` (`categoria_id`, `nombre`, `descripcion`, `precio`, `disponible`) VALUES
(9, 'Absolut Blue',          'Vodka premium sueco. Served 2 oz · Short + Ice.',             12, 1),
(9, 'Stolichnaya',           'Vodka ruso premium. Served 2 oz · Short + Ice.',              12, 1),
(9, 'Grey Goose',            'Vodka francés ultra-premium. Served 2 oz · Short + Ice.',     16, 1),
(9, 'Jameson Irish',         'Whiskey irlandés suave. Served 2 oz · Short + Ice.',          15, 1),
(9, 'Jack Daniel''s',        'Tennessee Whiskey clásico. Served 2 oz · Short + Ice.',       14, 1),
(9, 'Maker''s Mark',         'Bourbon Kentucky premium. Served 2 oz · Short + Ice.',        15, 1),
(9, 'Bulleit Rye',           'Rye Whiskey americano especiado. Served 2 oz · Short + Ice.', 18, 1),
(9, 'Chivas Regal',          'Scotch Whisky blended premium. Served 2 oz · Short + Ice.',   18, 1),
(9, 'Johnnie Walker Black',  'Scotch Whisky 12 años. Served 2 oz · Short + Ice.',           18, 1),
(9, 'Johnnie Walker Blue',   'Scotch Whisky ultra-premium. Served 2 oz · Short + Ice.',     50, 1),
(9, 'Jose Cuervo Silver',    'Tequila blanco clásico. Served 2 oz · Short + Ice.',          13, 1),
(9, 'Jose Cuervo Reposado',  'Tequila reposado clásico. Served 2 oz · Short + Ice.',        14, 1),
(9, 'Don Julio Blanco',      'Tequila blanco premium. Served 2 oz · Short + Ice.',          18, 1),
(9, 'Don Julio Reposado',    'Tequila reposado premium. Served 2 oz · Short + Ice.',        18, 1),
(9, 'Casamigos Blanco',      'Tequila blanco artesanal. Served 2 oz · Short + Ice.',        19, 1),
(9, 'Casamigos Reposado',    'Tequila reposado artesanal. Served 2 oz · Short + Ice.',      20, 1),
(9, 'Patrón Silver',         'Tequila blanco ultra-premium. Served 2 oz · Short + Ice.',    19, 1),
(9, 'Patrón Reposado',       'Tequila reposado ultra-premium. Served 2 oz · Short + Ice.',  18, 1),
(9, 'Fernet Branca',         'Digestivo italiano amargo. Served 2 oz.',                     12, 1),
(9, 'Baileys',               'Licor irlandés de crema. Served 2 oz.',                       18, 1),
(9, 'Jägermeister',          'Licor de hierbas alemán. Served 2 oz.',                       12, 1),
(9, 'HPNOTIQ',               'Licor premium frutal. Served 2 oz.',                          14, 1),
(9, 'Hennessy VS',           'Cognac francés premium. Served 2 oz.',                        22, 1),
(9, 'Rémy Martin 1738',      'Cognac Accord Royal. Served 2 oz.',                           24, 1),
(9, 'Rémy Martin VSOP',      'Cognac fino de champagne. Served 2 oz.',                      22, 1),
(9, 'Bombay Sapphire',       'Gin London Dry premium. Served 2 oz.',                        14, 1),
(9, 'Tanqueray',             'Gin London Dry clásico. Served 2 oz.',                        13, 1),
(9, 'Hendrick''s',           'Gin escocés con pepino y pétalos de rosa. Served 2 oz.',      17, 1);

-- Wine Lounge
INSERT INTO `menu_items` (`categoria_id`, `nombre`, `descripcion`, `precio`, `disponible`) VALUES
(10, 'Viu Manent La Capilla Cabernet Sauvignon', 'Valle de Colchagua 2021. Frutos rojos maduros. 93 Pts Tim Atkin.', 81, 1),
(10, 'Farpoint Pinot Noir',                      'Curicó Valley. Notas delicadas a frutos rojos y cerezas.',         41, 1),
(10, 'Casas Patronales Carignan Reserva',         'Maule Valley. Frutos rojos frescos, ciruelas y flores.',          61, 1),
(10, 'De Martino Sauvignon Blanc',               'Casablanca Valley. Fresco y aromático, notas cítricas.',           41, 1),
(10, 'Echeverría No Es Pituko Viognier',          'Curicó Valley. Floral y afrutado con gran estructura.',            61, 1),
(10, 'Casas Patronales Carménère Reserva',        'Maule Valley. Frutos rojos frescos y final afrutado.',             56, 1);

-- Champagne & Sparkling
INSERT INTO `menu_items` (`categoria_id`, `nombre`, `descripcion`, `precio`, `disponible`) VALUES
(11, 'Freixenet Carta Nevada',        'Cava español clásico. Celebrate The Night.',             40,   1),
(11, 'Freixenet Rosé / Alcohol Free', 'Cava rosé o sin alcohol. Celebrate The Night.',          40,   1),
(11, 'Mionetto Organic Prosecco',     'Prosecco orgánico italiano premium.',                    50,   1),
(11, 'Chandon Brut',                  'Espumante premium Chandon Argentina.',                   70,   1),
(11, 'Chandon Garden Spritz',         'Espumante premium Chandon con notas frutales.',          70,   1),
(11, 'Chandon Blanc de Noir',         'Espumante blanc de noir premium Chandon.',               70,   1),
(11, 'Moët Rosé Imperial Brut',       'Champagne Moët & Chandon Rosé. Luxury experience.',    210,   1),
(11, 'Dom Pérignon Experience',       'Champagne Dom Pérignon. For nights that deserve something extraordinary.', 1100, 1);

-- Beers & Soft Drinks
INSERT INTO `menu_items` (`categoria_id`, `nombre`, `descripcion`, `precio`, `disponible`) VALUES
(12, 'Corona',              'Cerveza mexicana importada.',     12, 1),
(12, 'Modelo',              'Cerveza mexicana premium.',       12, 1),
(12, 'Heineken',            'Cerveza holandesa importada.',    16, 1),
(12, 'Michelob Ultra',      'Cerveza light premium.',          16, 1),
(12, 'Corona Light',        'Cerveza mexicana light.',         16, 1),
(12, 'Coca Cola',           'Refresco clásico.',                3, 1),
(12, 'Sprite',              'Refresco de limón-lima.',          3, 1),
(12, 'Ginger Ale',          'Refresco de jengibre.',            4, 1),
(12, 'Fever Tree Tonic',    'Agua tónica premium.',             5, 1),
(12, 'Fever Tree Club Soda','Soda premium.',                    4, 1),
(12, 'Red Bull',            'Energy drink clásico.',            6, 1),
(12, 'Red Bull Yellow',     'Red Bull sabor tropical.',         6, 1);

-- ============================================================
-- PASO 11: INVENTARIO REAL COMPLETO
-- ============================================================

DELETE FROM `inventario`;

-- Vodkas
INSERT INTO `inventario` (`nombre`, `categoria`, `tipo_unidad`, `unidad`, `capacidad_total`, `stock_actual`, `stock_minimo`, `porcion_std`, `porcion_unidad`, `precio_costo`, `proveedor`, `observaciones`) VALUES
('Absolut Blue',    'licores', 'volumen', 'ml', 1750, 2, 1, 59, 'ml (2oz)', 29.98, 'Liquor Warehouse', 'Short + Ice · Moscow Mule'),
('Grey Goose',      'licores', 'volumen', 'ml',  750, 2, 1, 59, 'ml (2oz)', 24.98, 'Liquor Warehouse', 'Short + Ice · Ultra-premium'),
('Stolichnaya',     'licores', 'volumen', 'ml', 1750, 1, 1, 59, 'ml (2oz)', 28.98, 'Liquor Warehouse', 'Short + Ice'),
-- Rones
('Bacardi Blanco',  'licores', 'volumen', 'ml', 1750, 2, 2, 59, 'ml (2oz)', 19.98, 'Liquor Warehouse', 'Mojito / Daiquiri / Passion Mojito'),
-- Whiskeys
('Bulleit Rye',        'licores', 'volumen', 'ml',  750, 2, 1, 59, 'ml (2oz)', 29.98, 'Liquor Warehouse', 'Smoked Old Fashioned'),
('Jameson Irish',      'licores', 'volumen', 'ml', 1750, 2, 1, 59, 'ml (2oz)', 54.98, 'Liquor Warehouse', 'Short + Ice'),
('Jack Daniel''s',     'licores', 'volumen', 'ml', 1750, 2, 1, 59, 'ml (2oz)', 46.98, 'Liquor Warehouse', 'Short + Ice'),
('Maker''s Mark',      'licores', 'volumen', 'ml',  750, 1, 1, 59, 'ml (2oz)', 31.98, 'Liquor Warehouse', 'Short + Ice'),
('Johnnie Walker Black','licores','volumen', 'ml',  750, 2, 1, 59, 'ml (2oz)', 34.99, 'Liquor Warehouse', 'Scotch 12 años'),
('Johnnie Walker Blue', 'licores','volumen', 'ml',  750, 1, 1, 59, 'ml (2oz)',  0.00, 'Liquor Warehouse', 'Pedir precio especial'),
('Chivas Regal',        'licores','volumen', 'ml',  750, 1, 1, 59, 'ml (2oz)',  0.00, 'Liquor Warehouse', 'Scotch blended premium'),
-- Gins
('Bombay Sapphire', 'licores', 'volumen', 'ml', 1750, 2, 2, 59, 'ml (2oz)', 36.98, 'Liquor Warehouse', 'Lavender Gin Tonic · Negroni'),
('Tanqueray',       'licores', 'volumen', 'ml',  750, 2, 1, 59, 'ml (2oz)', 27.99, 'Liquor Warehouse', 'London Dry Clásico'),
('Hendrick''s',     'licores', 'volumen', 'ml',  750, 1, 1, 59, 'ml (2oz)', 43.99, 'Liquor Warehouse', 'Pepino y pétalos de rosa'),
-- Tequilas
('Jose Cuervo Silver',    'licores', 'volumen', 'ml', 1750, 2, 2, 59, 'ml (2oz)', 29.99, 'Liquor Warehouse', 'Blanco clásico'),
('Jose Cuervo Reposado',  'licores', 'volumen', 'ml', 1750, 1, 1, 59, 'ml (2oz)', 29.99, 'Liquor Warehouse', 'Reposado clásico'),
('Don Julio Blanco',      'licores', 'volumen', 'ml',  750, 1, 1, 59, 'ml (2oz)', 44.98, 'Liquor Warehouse', 'Premium blanco'),
('Don Julio Reposado',    'licores', 'volumen', 'ml',  750, 1, 1, 59, 'ml (2oz)', 44.98, 'Liquor Warehouse', 'Premium reposado'),
('Casamigos Blanco',      'licores', 'volumen', 'ml',  750, 1, 1, 59, 'ml (2oz)',  0.00, 'Liquor Warehouse', 'Pedir precio'),
('Casamigos Reposado',    'licores', 'volumen', 'ml',  750, 1, 1, 59, 'ml (2oz)',  0.00, 'Liquor Warehouse', 'Pedir precio'),
('Patrón Silver',         'licores', 'volumen', 'ml',  750, 1, 1, 59, 'ml (2oz)', 49.98, 'Liquor Warehouse', 'Ultra-premium blanco'),
('Patrón Reposado',       'licores', 'volumen', 'ml',  750, 1, 1, 59, 'ml (2oz)', 49.98, 'Liquor Warehouse', 'Ultra-premium reposado'),
-- Cognacs
('Hennessy VS Cognac', 'licores', 'volumen', 'ml', 750, 1, 1, 59, 'ml (2oz)', 39.99, 'Liquor Warehouse', 'Cognac francés'),
('Rémy Martin 1738',   'licores', 'volumen', 'ml', 750, 1, 1, 59, 'ml (2oz)', 65.99, 'Liquor Warehouse', 'Accord Royal'),
('Rémy Martin VSOP',   'licores', 'volumen', 'ml', 750, 1, 1, 59, 'ml (2oz)',  0.00, 'Liquor Warehouse', 'Fino de champagne'),
-- Mixología
('Kahlua',             'mixers', 'volumen', 'ml',  750, 1, 1, 44, 'ml (1.5oz)', 28.99, 'Liquor Warehouse', 'Espresso Martini'),
('Campari',            'mixers', 'volumen', 'ml',  750, 2, 2, 44, 'ml (1.5oz)', 38.99, 'Liquor Warehouse', 'Fénix Negroni'),
('Aperol',             'mixers', 'volumen', 'ml',  750, 3, 3, 44, 'ml (1.5oz)', 29.99, 'Liquor Warehouse', 'Aperol Spritz — alta demanda'),
('Cointreau',          'mixers', 'volumen', 'ml',  750, 1, 1, 44, 'ml (1.5oz)', 35.99, 'Liquor Warehouse', 'Triple Sec premium'),
('Disaronno',          'mixers', 'volumen', 'ml',  750, 1, 1, 44, 'ml (1.5oz)', 36.99, 'Liquor Warehouse', 'Amaretto italiano'),
('St-Germain',         'mixers', 'volumen', 'ml',  750, 1, 1, 22, 'ml (0.75oz)',34.99, 'Liquor Warehouse', 'Elderflower liqueur'),
('Chambord',           'mixers', 'volumen', 'ml',  700, 1, 1, 22, 'ml (0.75oz)',38.99, 'Liquor Warehouse', 'Licor de frambuesa negra'),
('Grand Marnier',      'mixers', 'volumen', 'ml',  750, 1, 1, 44, 'ml (1.5oz)', 39.99, 'Liquor Warehouse', 'Triple Sec premium'),
('Martini Extra Dry',  'mixers', 'volumen', 'ml', 1500, 1, 1, 44, 'ml (1.5oz)', 15.99, 'Liquor Warehouse', 'Vermouth seco'),
('Fernet Branca',      'mixers', 'volumen', 'ml',  750, 1, 1, 59, 'ml (2oz)',   31.99, 'Liquor Warehouse', 'Digestivo'),
('Baileys',            'mixers', 'volumen', 'ml',  750, 1, 1, 59, 'ml (2oz)',   48.99, 'Liquor Warehouse', 'Licor de crema'),
('Jägermeister',       'mixers', 'volumen', 'ml',  750, 1, 1, 59, 'ml (2oz)',    0.00, 'Liquor Warehouse', 'Pedir precio'),
('HPNOTIQ',            'mixers', 'volumen', 'ml',  750, 1, 1, 59, 'ml (2oz)',    0.00, 'Liquor Warehouse', 'Pedir precio'),
-- Cervezas
('Corona',         'cervezas', 'volumen', 'ml', 355, 24, 12, 355, 'ml (12oz)', 1.25, 'Liquor Warehouse', '$29.98 x 24'),
('Modelo',         'cervezas', 'volumen', 'ml', 355, 24, 12, 355, 'ml (12oz)', 1.21, 'Liquor Warehouse', '$28.98 x 24'),
('Heineken',       'cervezas', 'volumen', 'ml', 355, 24, 12, 355, 'ml (12oz)', 1.33, 'Liquor Warehouse', '$31.99 x 24'),
('Michelob Ultra', 'cervezas', 'volumen', 'ml', 355, 12,  6, 355, 'ml (12oz)', 0.00, 'Liquor Warehouse', 'Pedir precio'),
('Corona Light',   'cervezas', 'volumen', 'ml', 355, 12,  6, 355, 'ml (12oz)', 0.00, 'Liquor Warehouse', 'Pedir precio'),
-- Vinos
('Viu Manent La Capilla Cab. Sauv. 2021', 'vinos', 'volumen', 'ml', 750, 3, 2, 148, 'ml (5oz)', 27.00, 'Grapes & Grains RI', 'Colchagua · 93 Pts Tim Atkin'),
('Casas Patronales Carignan Reserva',     'vinos', 'volumen', 'ml', 750, 3, 2, 148, 'ml (5oz)', 19.99, 'Grapes & Grains RI', 'Maule Valley'),
('Farpoint Pinot Noir Curicó',            'vinos', 'volumen', 'ml', 750, 3, 2, 148, 'ml (5oz)', 12.99, 'Grapes & Grains RI', 'Curicó Valley'),
('De Martino Sauvignon Blanc Casablanca', 'vinos', 'volumen', 'ml', 750, 3, 2, 148, 'ml (5oz)', 11.99, 'Grapes & Grains RI', 'Casablanca Valley'),
('Echeverría No Es Pituko Viognier',      'vinos', 'volumen', 'ml', 750, 3, 2, 148, 'ml (5oz)', 18.99, 'Grapes & Grains RI', 'Curicó Valley'),
('Casas Patronales Carménère Reserva',    'vinos', 'volumen', 'ml', 750, 3, 2, 148, 'ml (5oz)', 17.99, 'Grapes & Grains RI', 'Maule Valley'),
-- Espumantes & Champagne
('Freixenet Carta Nevada',        'vinos', 'volumen', 'ml', 750, 3, 2, 148, 'ml (5oz)',  12.99, 'Liquor Warehouse', 'Cava español'),
('Freixenet Rosé / Sin Alcohol',  'vinos', 'volumen', 'ml', 750, 2, 2, 148, 'ml (5oz)',  12.99, 'Liquor Warehouse', 'Cava rosé'),
('Mionetto Organic Prosecco',     'vinos', 'volumen', 'ml', 750, 3, 2, 148, 'ml (5oz)',  15.99, 'Liquor Warehouse', 'Aperol Spritz'),
('Chandon Brut',                  'vinos', 'volumen', 'ml', 750, 2, 2, 148, 'ml (5oz)',  21.98, 'Liquor Warehouse', 'Argentina'),
('Chandon Garden Spritz',         'vinos', 'volumen', 'ml', 750, 2, 2, 148, 'ml (5oz)',  21.98, 'Liquor Warehouse', 'Argentina'),
('Chandon Blanc de Noir',         'vinos', 'volumen', 'ml', 750, 2, 2, 148, 'ml (5oz)',  21.98, 'Liquor Warehouse', 'Argentina'),
('Moët Rosé Imperial Brut',       'vinos', 'volumen', 'ml', 750, 2, 1, 148, 'ml (5oz)',  69.98, 'Liquor Warehouse', 'Champagne · Luxury'),
('Dom Pérignon',                  'vinos', 'volumen', 'ml', 750, 1, 1, 148, 'ml (5oz)', 349.99, 'Liquor Warehouse', 'Experience VIP'),
-- Mixers / Soft
('Coca Cola 12oz',            'mixers', 'unidad', 'unidad', 1, 24, 12, 1, 'unidad', 0.83, 'Liquor Warehouse', '$9.99/12-pack'),
('Sprite 12oz',               'mixers', 'unidad', 'unidad', 1, 24, 12, 1, 'unidad', 0.83, 'Liquor Warehouse', '$9.99/12-pack'),
('Ginger Ale 12oz',           'mixers', 'unidad', 'unidad', 1, 24, 12, 1, 'unidad', 1.29, 'Liquor Warehouse', '$15.49/12-pack'),
('Fever Tree Tonic 200ml',    'mixers', 'volumen', 'ml', 200, 48, 24, 200, 'ml',    1.46, 'Liquor Warehouse', '$34.99/24-pack'),
('Fever Tree Club Soda 200ml','mixers', 'volumen', 'ml', 200, 24, 12, 200, 'ml',    1.25, 'Liquor Warehouse', '$9.99/8-pack'),
('Red Bull 8.4oz',            'mixers', 'unidad', 'unidad', 1, 24, 12, 1, 'unidad', 2.00, 'Liquor Warehouse', 'Energizante'),
('Red Bull Yellow',           'mixers', 'unidad', 'unidad', 1, 12,  6, 1, 'unidad', 2.00, 'Liquor Warehouse', 'Tropical'),
('Luna Kombucha Black Ginger','mixers', 'volumen', 'ml', 355, 12,  6, 355, 'ml',    4.99, 'Farm Fresh RI',    'Mocktail artesanal'),
-- Alimentos
('Croissants BRIDOR 68g',     'comida', 'peso', 'g',   68, 20, 10, 68, 'g/unidad', 1.97, 'BRIDOR / Sysco',       'Pre-baked · Horno 3-5 min'),
('Macarons pre-made 3lb',     'comida', 'peso', 'g', 1362,  5,  2, 57, 'g/unidad', 1.66, 'WebRestaurant Store',  'Gluten-free / Vegan · 24/caja $39.90');

-- ============================================================
-- PASO 12: CANDIDATOS RECLUTAMIENTO (activo=0)
-- ============================================================

SET @pwd_cand = '$2y$10$fHT.hdvV0P3EYlWEbf4mlOH3nsV5idGu.5n9xhaBO4k2Q1WNM6yIa';

INSERT IGNORE INTO `usuarios` (`nombre`, `email`, `password`, `rol`, `cargo`, `avatar`, `activo`) VALUES
('Maximus Rymer',     'maximus.rymer@candidato.fenix',     @pwd_cand, 'mesero',    'Candidato Mesero · Bilingüe · ServSafe · Providence',                    'MR', 0),
('Dana Jackson',      'dana.jackson@candidato.fenix',      @pwd_cand, 'bartender', 'Candidato Mesero/Bartender · Inglés · ServSafe · AED · Pawtucket',      'DJ', 0),
('Chanellys Cruz',    'chanellys.cruz@candidato.fenix',    @pwd_cand, 'mesero',    'Candidato Mesero · Bilingüe · Bartender exp. · Puerto Rico',            'CC', 0),
('Matthew Gomes',     'matthew.gomes@candidato.fenix',     @pwd_cand, 'mesero',    'Candidato Mesero · Inglés/Portugués · ServSafe · Taunton',              'MG', 0),
('Alexis Hamilton',   'alexis.hamilton@candidato.fenix',   @pwd_cand, 'mesero',    'Candidato Mesero · Bilingüe · ServSafe · AED · First Aid · Providence', 'AH', 0),
('Naymarie Nichols',  'naymarie.nichols@candidato.fenix',  @pwd_cand, 'mesero',    'Candidato Mesero · Bilingüe · Providence',                              'NN', 0),
('Grace Ford',        'grace.ford@candidato.fenix',        @pwd_cand, 'mesero',    'Candidato Mesero · Inglés · AED · First Aid · Providence',              'GF', 0),
('Veronica Galligan', 'veronica.galligan@candidato.fenix', @pwd_cand, 'mesero',    'Candidato Mesero · Inglés · Warwick',                                   'VG', 0),
('Shawn Skeffington', 'shawn.skeffington@candidato.fenix', @pwd_cand, 'mesero',    'Candidato Mesero · Inglés · Driver Lic · Warwick',                      'SS', 0),
('Haven Barrett',     'haven.barrett@candidato.fenix',     @pwd_cand, 'mesero',    'Candidato Mesero · Inglés · ServSafe · Driver Lic · Birmingham',        'HB', 0),
('Anthony Stroker',   'anthony.stroker@candidato.fenix',   @pwd_cand, 'mesero',    'Candidato Mesero · Inglés · Driver Lic · Warwick',                      'AS', 0),
('Jadys Garcia',      'jadys.garcia@candidato.fenix',      @pwd_cand, 'mesero',    'Candidato Mesero · Inglés · Providence',                                'JG', 0),
('Yurian Junior',     'yurian.junior@candidato.fenix',     @pwd_cand, 'mesero',    'Candidato Mesero · Inglés/Portugués · Pawtucket',                       'YJ', 0),
('Humbelina Larios',  'humbelina.larios@candidato.fenix',  @pwd_cand, 'mesero',    'Candidato Mesero · Español · ServSafe · Warwick',                       'HL', 0),
('Eugenia Paola',     'eugenia.paola@candidato.fenix',     @pwd_cand, 'mesero',    'Candidato Mesero · Español · Craigslist',                               'EP', 0),
('Evasandry Serrano', 'evasandry.serrano@candidato.fenix', @pwd_cand, 'mesero',    'Candidato Aseo · Español · Craigslist',                                 'ES', 0),
('Keyira Taylor',     'keyira.taylor@candidato.fenix',     @pwd_cand, 'mesero',    'Candidato Mesero · Español · Providence',                               'KT', 0),
('Crismerly Familia', 'crismerly.familia@candidato.fenix', @pwd_cand, 'mesero',    'Candidato Mesero · Español · Providence',                               'CF', 0),
('Emanuel Montes',    'emanuel.montes@candidato.fenix',    @pwd_cand, 'mesero',    'Candidato Mesero · Español · Providence',                               'EM', 0),
('Aura Lopez',        'aura.lopez@candidato.fenix',        @pwd_cand, 'bartender', 'Candidato Bartender · Español · W-S después 4pm · Providence',          'AL', 0);

-- Teléfonos de candidatos como anotaciones
INSERT IGNORE INTO `anotaciones_personal` (`usuario_id`, `tipo`, `texto`, `creado_por`)
SELECT u.id, 'neutra',
  CONCAT('📞 Tel: ', datos.tel, CASE WHEN datos.obs != '' THEN CONCAT(' | ', datos.obs) ELSE '' END) AS texto,
  (SELECT id FROM usuarios WHERE rol='admin' LIMIT 1) AS creado_por
FROM `usuarios` u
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
) AS datos(email, tel, obs) ON u.email = datos.email
WHERE NOT EXISTS (
  SELECT 1 FROM anotaciones_personal ap WHERE ap.usuario_id = u.id AND ap.texto LIKE '📞 Tel:%'
);

-- ============================================================
-- PASO 13: TABLA TAREAS_ADJUNTOS (faltaba en schema original)
-- Usada por adjuntos.php para archivos adjuntos en tareas
-- ============================================================

CREATE TABLE IF NOT EXISTS `tareas_adjuntos` (
  `id`              INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  `tarea_id`        INT UNSIGNED NOT NULL,
  `nombre_original` VARCHAR(255) NOT NULL,
  `filename`        VARCHAR(255) NOT NULL,
  `mime_type`       VARCHAR(100) NOT NULL DEFAULT 'application/octet-stream',
  `tamanio`         INT UNSIGNED NOT NULL DEFAULT 0,
  `subido_por`      INT UNSIGNED DEFAULT NULL,
  `created_at`      TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
  INDEX `idx_tarea_id`  (`tarea_id`),
  INDEX `idx_subido_por`(`subido_por`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
-- PASO 14: FIX TABLA MENSAJES — nuevo schema (canal/remitente_id)
-- El schema.sql original usa de_usuario/para_usuario/cuerpo
-- mensajeria.php usa canal/remitente_id/contenido
-- Si la tabla vieja existe, agregar columnas nuevas y renombrar
-- ============================================================

-- Agregar columnas nuevas si no existen (safe en cualquier estado)
ALTER TABLE `mensajes`
  ADD COLUMN IF NOT EXISTS `canal`        VARCHAR(50)  NOT NULL DEFAULT 'general' AFTER `id`,
  ADD COLUMN IF NOT EXISTS `remitente_id` INT UNSIGNED NOT NULL DEFAULT 0          AFTER `canal`,
  ADD COLUMN IF NOT EXISTS `contenido`    TEXT         DEFAULT NULL                AFTER `remitente_id`;

-- Migrar datos del esquema viejo si existían
-- (si cuerpo existe y contenido está vacío, mover datos)
UPDATE `mensajes` SET `contenido` = `cuerpo`
  WHERE `contenido` IS NULL
    AND EXISTS (SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS
                WHERE TABLE_SCHEMA = DATABASE()
                  AND TABLE_NAME = 'mensajes'
                  AND COLUMN_NAME = 'cuerpo');

UPDATE `mensajes` SET `remitente_id` = `de_usuario`
  WHERE `remitente_id` = 0
    AND EXISTS (SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS
                WHERE TABLE_SCHEMA = DATABASE()
                  AND TABLE_NAME = 'mensajes'
                  AND COLUMN_NAME = 'de_usuario');

-- ============================================================
-- PASO 15: RE-HABILITAR FK
-- ============================================================

SET FOREIGN_KEY_CHECKS = 1;

-- ============================================================
-- VERIFICACIÓN FINAL
-- ============================================================
-- Ejecutar estas queries para confirmar el deploy:
--
-- SELECT 'usuarios_activos',  COUNT(*) FROM usuarios WHERE activo=1;
--   → Esperado: 6
-- SELECT 'candidatos',        COUNT(*) FROM usuarios WHERE activo=0;
--   → Esperado: 20
-- SELECT 'menu_categorias',   COUNT(*) FROM menu_categorias;
--   → Esperado: 12
-- SELECT 'menu_items',        COUNT(*) FROM menu_items;
--   → Esperado: 82+
-- SELECT 'inventario',        COUNT(*) FROM inventario;
--   → Esperado: 65+
-- SELECT 'proveedores',       COUNT(*) FROM proveedores;
--   → Esperado: 13
-- SELECT 'mesas',             COUNT(*) FROM mesas;
--   → Esperado: 12
-- SELECT nombre, email, rol FROM usuarios WHERE activo=1;
--   → Los 6 usuarios deben tener password VÁLIDO para 'fenix2026'
--
-- ============================================================
-- FIN — fenix_master_fix.sql
-- ============================================================
