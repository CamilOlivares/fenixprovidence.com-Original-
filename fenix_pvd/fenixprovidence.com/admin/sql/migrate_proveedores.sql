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
