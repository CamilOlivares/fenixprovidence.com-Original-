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
