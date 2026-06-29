-- ============================================================
--  FÉNIX COFFEE & LOUNGE — CAPEX Ítems Reales
--  migrate_capex_real.sql
--  Fuente: FENIX PROVEEDORES + CARTA-FENIX.pdf + análisis de apertura
--  Ejecutar DESPUÉS de schema.sql
--  usuario_id = 1 (René Toro / Admin)
-- ============================================================

SET NAMES utf8mb4;

-- ============================================================
-- EQUIPAMIENTO & MOBILIARIO (WebRestaurant / Hotel Collection)
-- ============================================================
INSERT INTO capex (item, categoria, presupuesto, `real`, estado, proveedor, fecha_estimada, observaciones, usuario_id) VALUES

('Cubiertos Acopa Phoenix Gold 18/0 — Service for 12 (Case)',
 'Equipamiento Sala', 0, 0, 'pendiente',
 'WebRestaurant Store', '2026-07-01',
 'Acopa Phoenix Gold Forged Flatware Set · https://www.webstaurantstore.com/acopa-phoenix-gold-18-0-stainless-steel-forged-flatware-set-with-service-for-12-case/2678100GKIT.html · Confirmar qty necesaria para 60 pax', 1),

('Difusores de Ambiente Premium',
 'Equipamiento Ambiente', 0, 0, 'pendiente',
 'Hotel Collection', '2026-06-15',
 'Difusores aromáticos para sala, barra y baños · https://www.hotelcollection.com · Cotizar según m² del local', 1),

-- ============================================================
-- STOCK INICIAL LICORES (Liquor Warehouse)
-- Costo estimado basado en hoja LICOR — pedido inicial para apertura
-- ============================================================

('Stock Inicial — Vodka (Absolut Blue 1.75L x6 + Grey Goose 750ml x3)',
 'Inventario Licores', 270, 0, 'pendiente',
 'Liquor Warehouse', '2026-07-01',
 'Absolut Blue 1.75L x6 = $179.88 | Grey Goose 750ml x3 = $74.97 | Total est. $255', 1),

('Stock Inicial — Ron (Bacardi Blanco 1.75L x4)',
 'Inventario Licores', 100, 0, 'pendiente',
 'Liquor Warehouse', '2026-07-01',
 'Bacardi Blanco 1.75L x4 = $79.92 · Base para Passion Mojito (alta demanda)', 1),

('Stock Inicial — Whiskey & Bourbon (Jameson + Jack Daniel''s + Bulleit)',
 'Inventario Licores', 350, 0, 'pendiente',
 'Liquor Warehouse', '2026-07-01',
 'Jameson 1.75L x2=$109.96 | JD 1.75L x2=$93.96 | Bulleit 750ml x2=$59.96 | Maker''s x1=$31.98 | Total est. $296', 1),

('Stock Inicial — Gin (Bombay 1.75L x2 + Tanqueray + Hendrick''s)',
 'Inventario Licores', 200, 0, 'pendiente',
 'Liquor Warehouse', '2026-07-01',
 'Bombay 1.75L x2=$73.96 | Tanqueray 750ml x2=$55.98 | Hendrick''s 750ml x1=$43.99 | Total est. $174', 1),

('Stock Inicial — Tequila (Jose Cuervo + Don Julio + Patrón)',
 'Inventario Licores', 380, 0, 'pendiente',
 'Liquor Warehouse', '2026-07-01',
 'JC Silver 1.75L x2=$59.98 | JC Rep. 1.75L x1=$29.99 | Don Julio B. x1=$44.98 | Don Julio R. x1=$44.98 | Patron S. x1=$49.98 | Total est. $230', 1),

('Stock Inicial — Mixology (Aperol + Campari + Kahlua + Cointreau)',
 'Inventario Licores', 280, 0, 'pendiente',
 'Liquor Warehouse', '2026-07-01',
 'Aperol 750ml x3=$89.97 | Campari x2=$77.98 | Kahlua x1=$28.99 | Cointreau x1=$35.99 | St-Germain x1=$34.99 | Total est. $268', 1),

('Stock Inicial — Cognac & Digestivos (Hennessy + Fernet + Baileys)',
 'Inventario Licores', 220, 0, 'pendiente',
 'Liquor Warehouse', '2026-07-01',
 'Hennessy VS x1=$39.99 | Rémy 1738 x1=$65.99 | Fernet x1=$31.99 | Baileys x1=$48.99 | Total est. $187', 1),

-- ============================================================
-- STOCK INICIAL VINOS & ESPUMANTES (Grapes & Grains RI)
-- ============================================================

('Stock Inicial — Vinos Chilenos (6 etiquetas × 3 botellas c/u)',
 'Inventario Vinos', 320, 0, 'pendiente',
 'Grapes & Grains RI', '2026-07-01',
 'Viu Manent x3=$81 | Farpoint x3=$38.97 | Casas Pat. Carignan x3=$59.97 | De Martino x3=$35.97 | Echeverría x3=$56.97 | Carménère x3=$53.97 | Total est. $327 | Web: grapesandgrainsri.com', 1),

('Stock Inicial — Espumantes (Freixenet + Mionetto + Chandon)',
 'Inventario Vinos', 400, 0, 'pendiente',
 'Liquor Warehouse', '2026-07-01',
 'Freixenet Nevada x3=$38.97 | Freixenet Rosé x3=$38.97 | Mionetto x3=$47.97 | Chandon Brut x4=$87.92 | Chandon GS x2=$43.96 | Total est. $258', 1),

('Stock Inicial — Champagne VIP (Moët Rosé x2 + Dom Pérignon x1)',
 'Inventario Vinos', 490, 0, 'pendiente',
 'Liquor Warehouse', '2026-07-01',
 'Moët Rosé Imperial Brut x2=$139.96 | Dom Pérignon x1=$349.99 | Total est. $490 · Solo para eventos VIP especiales', 1),

-- ============================================================
-- STOCK INICIAL CERVEZAS & BEBIDAS
-- ============================================================

('Stock Inicial — Cervezas Importadas (Corona + Modelo + Heineken)',
 'Inventario Bebidas', 275, 0, 'pendiente',
 'Liquor Warehouse', '2026-07-01',
 'Corona 24pk x3=$89.94 | Modelo 24pk x3=$86.94 | Heineken 24pk x2=$63.98 | Total est. $241', 1),

('Stock Inicial — Mixers & Bebidas (Fever Tree + Coca Cola + Red Bull)',
 'Inventario Bebidas', 180, 0, 'pendiente',
 'Liquor Warehouse', '2026-07-01',
 'Fever Tree Tonic 24pk x3=$104.97 | Fever Tree Soda x2=$19.98 | Coca Cola 12pk x2=$19.98 | Red Bull x24=$48 | Total est. $193', 1),

-- ============================================================
-- PANADERÍA & BAKERY (BRIDOR via Sysco)
-- ============================================================

('Pedido Inicial BRIDOR — Croissants y Panadería',
 'Inventario Alimentos', 600, 0, 'pendiente',
 'BRIDOR / Sysco', '2026-07-01',
 'Croissants 68g x4 cajas (20 un c/u)=$80 | Bridor Ready x4 cajas (36 un c/u)=$283.16 | Macarons x2 cajas (24 un c/u)=$79.80 | Total est. $443 | Code Bridor Ready: 400015887588 | Horno 3-5 min', 1),

-- ============================================================
-- PROVEEDORES FRESCOS — Primera orden de apertura
-- ============================================================

('Primera Orden — Farm Fresh Rhode Island (Frui & Veg)',
 'Inventario Alimentos', 300, 0, 'pendiente',
 'Farm Fresh Rhode Island', '2026-07-01',
 'Palta, masa madre, microgreens, rabanitos, pepino, berries para bowls y toasts · info@farmfreshri.org · farmfreshri.org', 1),

('Primera Orden — Narragansett Creamery (Quesos)',
 'Inventario Alimentos', 200, 0, 'pendiente',
 'Narragansett Creamery', '2026-07-01',
 'Queso crema, Brie, Havarti para tablas y croissants · info@narragansettcreamery.com · 50 Sims Ave, Providence', 1),

('Primera Orden — Seven Stars Bakery (Pan artesanal)',
 'Inventario Alimentos', 150, 0, 'pendiente',
 'Seven Stars Bakery', '2026-07-01',
 'Masa madre artesanal para todos los Toasts (Avocado Toast, Nordic Salmon, Serrano, etc.) · 820 Hope St, Providence · 24 hrs', 1),

('Primera Orden — Luna Kombucha (Farm Fresh RI)',
 'Inventario Bebidas', 120, 0, 'pendiente',
 'Luna Kombucha / Farm Fresh RI', '2026-07-01',
 'Black Ginger Hibiscus 12oz · $4.99/unit · Pedido mensual · Vida útil 90 días', 1),

-- ============================================================
-- LICORES PREMIUM VIP (para eventos especiales)
-- ============================================================

('Stock Premium — Johnnie Walker Blue + Casamigos + Patrón',
 'Inventario Licores', 350, 0, 'pendiente',
 'Liquor Warehouse', '2026-07-15',
 'JW Blue 750ml x1 + Casamigos Blanco x1 + Casamigos Rep. x1 + Patrón Reposado x1 · Para experiencia VIP y spirits premium · Total est. $200-350', 1);

-- ============================================================
-- RESUMEN CAPEX INICIAL ESTIMADO
-- ============================================================
-- Equipamiento Sala/Ambiente:    ~$500–800
-- Stock Licores (apertura):      ~$1,900
-- Stock Vinos & Espumantes:      ~$1,080
-- Stock Cervezas & Bebidas:      ~$435
-- Stock Alimentos (apertura):    ~$1,270
-- Stock Premium VIP:             ~$350
-- TOTAL ESTIMADO APERTURA:       ~$5,535–6,000
-- ============================================================
