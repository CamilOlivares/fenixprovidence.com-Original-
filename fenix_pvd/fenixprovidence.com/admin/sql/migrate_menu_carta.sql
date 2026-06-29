-- ============================================================
--  FÉNIX COFFEE & LOUNGE — Carta Definitiva (Mayo 2026)
--  migrate_menu_carta.sql
--  Fuente: CARTA-FENIX.pdf  |  fenixprovidence.com
--  Ejecutar DESPUÉS de schema.sql
-- ============================================================

SET NAMES utf8mb4;

-- Limpiar datos previos de prueba
TRUNCATE TABLE menu_recetas;
TRUNCATE TABLE menu_items;
TRUNCATE TABLE menu_categorias;

-- ============================================================
-- 1. CATEGORÍAS (en orden de la carta)
-- ============================================================
INSERT INTO menu_categorias (id, nombre, orden) VALUES
(1,  'Morning Bakery',          1),
(2,  'Toasts & Brunch',         2),
(3,  'Bowls Premium',           3),
(4,  'Tablas & Experiencias',   4),
(5,  'Pâtisserie & Desserts',   5),
(6,  'Coffee & Matcha',         6),
(7,  'Mocktails & Refresh',     7),
(8,  'Signature Cocktails',     8),
(9,  'Premium Spirits',         9),
(10, 'Wine Lounge',            10),
(11, 'Champagne & Sparkling',  11),
(12, 'Beers & Soft Drinks',    12);

-- ============================================================
-- 2. ÍTEMS DEL MENÚ
-- ============================================================

-- ── Morning Bakery (cat 1) ────────────────────────────────
INSERT INTO menu_items (categoria_id, nombre, descripcion, precio, disponible) VALUES
(1, 'French Croissant',      'Croissant mantequilla premium estilo europeo.',                                              6,  1),
(1, 'Chocolate Croissant',   'Hojaldre francés con chocolate interior premium.',                                           8,  1),
(1, 'Cinnamon Roll',         'Croissant mantequilla premium estilo europeo con canela.',                                   8,  1),
(1, 'Croissant Lounge',      'Croissant premium con salmón ahumado y queso crema ciboulette.',                            18,  1),
(1, 'Ole Croissant Lounge',  'Croissant premium con Jamón Serrano y queso crema ciboulette.',                             18,  1);

-- ── Toasts & Brunch (cat 2) ──────────────────────────────
INSERT INTO menu_items (categoria_id, nombre, descripcion, precio, disponible) VALUES
(2, 'Avocado Toast Lounge',  'Palta cremosa, huevo poche, rabanitos y microgreens sobre masa madre artesanal.',            16,  1),
(2, 'Nordic Salmon Toast',   'Salmón ahumado, queso crema de hierbas, pepino fresco y limón verde.',                      16,  1),
(2, 'Serrano Toast',         'Jamón serrano, rúcula fresca, tomates cherry confitados y aceite oliva premium.',            17,  1),
(2, 'Honey Walnut Toast',    'Nueces tostadas y reducción de aceto balsámico con miel y queso crema.',                    16,  1),
(2, 'Beetroot Garden Toast', 'Hummus de beterraga, pepino, rabanitos, tomates cherry y mix de brotes frescos.',            16,  1);

-- ── Bowls Premium (cat 3) ────────────────────────────────
INSERT INTO menu_items (categoria_id, nombre, descripcion, precio, disponible) VALUES
(3, 'Bowl Mediterráneo',     'Yogurt griego premium con berries frescos y granola.',                                       16,  1),
(3, 'Nordic Salmon Bowl',    'Bowl premium con salmón, yogurt griego y berries frescos.',                                  18,  1),
(3, 'Green Avocado Bowl',    'Bowl verde con palta, yogurt griego y berries frescos.',                                     17,  1);

-- ── Tablas & Experiencias (cat 4) ────────────────────────
INSERT INTO menu_items (categoria_id, nombre, descripcion, precio, disponible) VALUES
(4, 'Fénix Signature Board', 'Brie, havarti, jamón serrano, frutos secos, aceitunas marinadas y pita chips. Designed To Share.',    24,  1),
(4, 'Nordic Smoked Board',   'Selección premium de salmón ahumado, trucha ahumada, quesos suaves, frutos secos y crackers artesanales.',  32,  1),
(4, 'Midnight Tuna Cones',   '6 conos crispy premium con avocado, tartar de atún y semillas de sésamo.',                  38,  1);

-- ── Pâtisserie & Desserts (cat 5) ────────────────────────
INSERT INTO menu_items (categoria_id, nombre, descripcion, precio, disponible) VALUES
(5, 'Tarta Pistacho & Chocolate', 'Hojaldre francés con relleno de pistacho y chocolate interior premium.',               15,  1),
(5, 'Tarta Hojaldre Frutal',      'Hojaldre mantequilla con crema pastelera y berries frescos.',                          13,  1),
(5, 'Basque Cheesecake Fénix',    'Cheesecake estilo vasco horneado premium. Signature Dessert.',                          15,  1),
(5, 'Tiramisu Lounge',            'Tiramisú artesanal premium.',                                                           13,  1),
(5, 'Lava Cake Fénix',            'Chocolate premium con centro líquido y frutos rojos.',                                  16,  1);

-- ── Coffee & Matcha (cat 6) ──────────────────────────────
INSERT INTO menu_items (categoria_id, nombre, descripcion, precio, disponible) VALUES
(6, 'Americano',        'Espresso premium con agua filtrada.',                              4,  1),
(6, 'Espresso',         'Espresso italiano intenso.',                                       4,  1),
(6, 'Cappuccino',       'Espresso con leche texturizada y latte art.',                      6,  1),
(6, 'Latte',            'Café espresso con leche cremosa.',                                 7,  1),
(6, 'Pistachio Latte',  'Latte signature con pistacho premium.',                            9,  1),
(6, 'Vainilla Latte',   'Latte premium con vainilla suave.',                                8,  1),
(6, 'Matcha Latte',     'Matcha ceremonial japonés con leche texturizada.',                 8,  1),
(6, 'Coffee Tonic',     'Espresso premium con agua tónica y notas cítricas.',               8,  1),
(6, 'Iced Latte',       'Espresso frío con leche cremosa y hielo.',                         8,  1);

-- ── Mocktails & Refresh (cat 7) ──────────────────────────
INSERT INTO menu_items (categoria_id, nombre, descripcion, precio, disponible) VALUES
(7, 'Berry Lemonade',            'Limonada fresca con berries naturales.',                  8,  1),
(7, 'Tropical Mango Cooler',     'Mango natural, soda premium y cítricos.',                 9,  1),
(7, 'Pineapple Mint Refresher',  'Piña fresca, menta y limón verde.',                       9,  1),
(7, 'Luna Kombucha Black Ginger Hibiscus', 'Kombucha artesanal con hibiscus y ginger.',    7,  1),
(7, 'Red Bull Tropical',         'Red Bull Yellow con frutas tropicales.',                  10, 1);

-- ── Signature Cocktails (cat 8) ──────────────────────────
INSERT INTO menu_items (categoria_id, nombre, descripcion, precio, disponible) VALUES
(8, 'Espresso Martini',   'Vodka premium, espresso italiano y licor de café.',              16,  1),
(8, 'Midnight Matcha',    'Vodka premium, matcha ceremonial y perfil lounge.',              15,  1),
(8, 'Fénix Negroni',      'Gin premium, Campari y vermouth rosso.',                        17,  1),
(8, 'Aperol Spritz',      'Aperol, prosecco y soda premium.',                              14,  1),
(8, 'Passion Mojito',     'Ron blanco, maracuyá fresca, menta y soda.',                    15,  1),
(8, 'Pistachio Martini',  'Vodka premium, pistacho suave y crema ligera.',                 17,  1),
(8, 'Lavender Gin Tonic', 'Bombay Sapphire, tónica premium y lavender syrup.',             16,  1),
(8, 'Smoked Old Fashioned','Bourbon premium, bitter aromático y humo elegante.',           18,  1);

-- ── Premium Spirits (cat 9) — Vodka ──────────────────────
INSERT INTO menu_items (categoria_id, nombre, descripcion, precio, disponible) VALUES
(9, 'Absolut Blue',         'Vodka premium sueco. Served 2 oz · Short + Ice.',             12,  1),
(9, 'Stolichnaya',          'Vodka ruso premium. Served 2 oz · Short + Ice.',              12,  1),
(9, 'Grey Goose',           'Vodka francés ultra-premium. Served 2 oz · Short + Ice.',     16,  1),
-- Whiskey & Bourbon
(9, 'Jameson Irish',        'Whiskey irlandés suave. Served 2 oz · Short + Ice.',          15,  1),
(9, 'Jack Daniel''s',       'Tennessee Whiskey clásico. Served 2 oz · Short + Ice.',       14,  1),
(9, 'Maker''s Mark',        'Bourbon Kentucky premium. Served 2 oz · Short + Ice.',        15,  1),
(9, 'Bulleit Rye',          'Rye Whiskey americano especiado. Served 2 oz · Short + Ice.', 18,  1),
(9, 'Chivas Regal',         'Scotch Whisky blended premium. Served 2 oz · Short + Ice.',   18,  1),
(9, 'Johnnie Walker Black', 'Scotch Whisky 12 años. Served 2 oz · Short + Ice.',           18,  1),
(9, 'Johnnie Walker Blue',  'Scotch Whisky ultra-premium. Served 2 oz · Short + Ice.',     50,  1),
-- Tequila
(9, 'Jose Cuervo Silver',   'Tequila blanco clásico. Served 2 oz · Short + Ice.',          13,  1),
(9, 'Jose Cuervo Reposado', 'Tequila reposado clásico. Served 2 oz · Short + Ice.',        14,  1),
(9, 'Don Julio Blanco',     'Tequila blanco premium. Served 2 oz · Short + Ice.',          18,  1),
(9, 'Don Julio Reposado',   'Tequila reposado premium. Served 2 oz · Short + Ice.',        18,  1),
(9, 'Casamigos Blanco',     'Tequila blanco artesanal. Served 2 oz · Short + Ice.',        19,  1),
(9, 'Casamigos Reposado',   'Tequila reposado artesanal. Served 2 oz · Short + Ice.',      20,  1),
(9, 'Patrón Silver',        'Tequila blanco ultra-premium. Served 2 oz · Short + Ice.',    19,  1),
(9, 'Patrón Reposado',      'Tequila reposado ultra-premium. Served 2 oz · Short + Ice.',  18,  1),
-- Digestifs & Aperitifs
(9, 'Fernet Branca',        'Digestivo italiano amargo. Served 2 oz.',                     12,  1),
(9, 'Baileys',              'Licor irlandés de crema. Served 2 oz.',                       18,  1),
(9, 'Jägermeister',         'Licor de hierbas alemán. Served 2 oz.',                       12,  1),
(9, 'HPNOTIQ',              'Licor premium frutal. Served 2 oz.',                           14,  1),
-- Cognac & Brandy
(9, 'Hennessy VS',          'Cognac francés premium. Served 2 oz.',                        22,  1),
(9, 'Rémy Martin 1738',     'Cognac Accord Royal. Served 2 oz.',                           24,  1),
(9, 'Rémy Martin VSOP',     'Cognac fino de champagne. Served 2 oz.',                      22,  1),
-- Gin
(9, 'Bombay Sapphire',      'Gin London Dry premium. Served 2 oz.',                        14,  1),
(9, 'Tanqueray',            'Gin London Dry clásico. Served 2 oz.',                        13,  1),
(9, 'Hendrick''s',          'Gin escocés con pepino y pétalos de rosa. Served 2 oz.',      17,  1);

-- ── Wine Lounge (cat 10) — Vinos Chilenos ─────────────────
INSERT INTO menu_items (categoria_id, nombre, descripcion, precio, disponible) VALUES
(10, 'Viu Manent La Capilla Cabernet Sauvignon', 'Valle de Colchagua 2021. Frutos rojos maduros, grosellas y suaves toques de tabaco. Taninos sedosos. 93 Pts Tim Atkin.',        81, 1),
(10, 'Farpoint Pinot Noir',                      'Curicó Valley. Notas delicadas a frutos rojos, cerezas y suaves especias. Ligero y elegante.',                                  41, 1),
(10, 'Casas Patronales Carignan Reserva',         'Maule Valley. Frutos rojos frescos, ciruelas y flores. Fresco y jugoso, taninos maduros.',                                      61, 1),
(10, 'De Martino Sauvignon Blanc',               'Casablanca Valley. Fresco y aromático, con notas cítricas y final vibrante.',                                                   41, 1),
(10, 'Echeverría No Es Pituko Viognier',          'Curicó Valley. Floral y afrutado con gran estructura. Premium Chilean Reserve.',                                                 61, 1),
(10, 'Casas Patronales Carménère Reserva',        'Maule Valley. Frutos rojos frescos, plumas y final afrutado persistente.',                                                       56, 1);

-- ── Champagne & Sparkling (cat 11) ───────────────────────
INSERT INTO menu_items (categoria_id, nombre, descripcion, precio, disponible) VALUES
(11, 'Freixenet Carta Nevada',        'Cava español clásico. Celebrate The Night.',          40,   1),
(11, 'Freixenet Rosé / Alcohol Free', 'Cava rosé o sin alcohol. Celebrate The Night.',        40,   1),
(11, 'Mionetto Organic Prosecco',     'Prosecco orgánico italiano premium.',                  50,   1),
(11, 'Chandon Brut',                  'Espumante premium Chandon Argentina.',                 70,   1),
(11, 'Chandon Garden Spritz',         'Espumante premium Chandon con notas frutales.',        70,   1),
(11, 'Chandon Blanc de Noir',         'Espumante blanc de noir premium Chandon.',             70,   1),
(11, 'Moët Rosé Imperial Brut',       'Champagne Moët & Chandon Rosé. Luxury experience.',   210,  1),
(11, 'Dom Pérignon Experience',       'Champagne Dom Pérignon. A unique celebration experience for nights that deserve something extraordinary.',  1100, 1);

-- ── Beers & Soft Drinks (cat 12) ─────────────────────────
INSERT INTO menu_items (categoria_id, nombre, descripcion, precio, disponible) VALUES
(12, 'Corona',             'Cerveza mexicana importada.',    12, 1),
(12, 'Modelo',             'Cerveza mexicana premium.',      12, 1),
(12, 'Heineken',           'Cerveza holandesa importada.',   16, 1),
(12, 'Michelob Ultra',     'Cerveza light premium.',         16, 1),
(12, 'Corona Light',       'Cerveza mexicana light.',        16, 1),
(12, 'Coca Cola',          'Refresco clásico.',               3, 1),
(12, 'Sprite',             'Refresco de limón-lima.',         3, 1),
(12, 'Ginger Ale',         'Refresco de jengibre.',           4, 1),
(12, 'Fever Tree Tonic',   'Agua tónica premium.',            5, 1),
(12, 'Fever Tree Club Soda','Soda premium.',                  4, 1),
(12, 'Red Bull',           'Energy drink clásico.',           6, 1),
(12, 'Red Bull Yellow',    'Red Bull sabor tropical.',        6, 1);

-- ============================================================
-- FIN — Total: 12 categorías · 82 ítems
-- ============================================================
