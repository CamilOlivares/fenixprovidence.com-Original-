-- ============================================================
--  FÉNIX BAR LOUNGE — Gramajes oficiales de recetas
--  Tabla: menu_recetas (menu_item_id, inventario_id, cantidad)
--  Ejecutar DESPUÉS de tener menu_items e inventario poblados.
--  Usa subqueries por nombre para no depender de IDs fijos.
-- ============================================================
-- INSTRUCCIÓN: Ejecutar en phpMyAdmin o cliente MySQL sobre
-- la base de datos del servidor fenixprovidence.com

SET NAMES utf8mb4;
SET foreign_key_checks = 0;

-- Asegurar que la tabla exista con la estructura correcta
CREATE TABLE IF NOT EXISTS `menu_recetas` (
  `id`            INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  `menu_item_id`  INT UNSIGNED NOT NULL,
  `inventario_id` INT UNSIGNED NOT NULL,
  `cantidad`      DECIMAL(10,3) NOT NULL DEFAULT 0,
  `creado_en`     TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY `uk_item_ing` (`menu_item_id`, `inventario_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ────────────────────────────────────────────────────────────
--  HELPER: procedimiento para insertar/actualizar gramajes
-- ────────────────────────────────────────────────────────────
DROP PROCEDURE IF EXISTS `insertar_gramaje`;
DELIMITER $$
CREATE PROCEDURE `insertar_gramaje`(
  IN p_item_nombre   VARCHAR(200),
  IN p_ing_nombre    VARCHAR(200),
  IN p_cantidad      DECIMAL(10,3)
)
BEGIN
  DECLARE v_item_id INT;
  DECLARE v_inv_id  INT;

  SELECT id INTO v_item_id FROM menu_items
    WHERE LOWER(nombre) LIKE LOWER(CONCAT('%', p_item_nombre, '%'))
    LIMIT 1;

  SELECT id INTO v_inv_id FROM inventario
    WHERE LOWER(nombre) LIKE LOWER(CONCAT('%', p_ing_nombre, '%'))
    LIMIT 1;

  IF v_item_id IS NOT NULL AND v_inv_id IS NOT NULL THEN
    INSERT INTO menu_recetas (menu_item_id, inventario_id, cantidad)
    VALUES (v_item_id, v_inv_id, p_cantidad)
    ON DUPLICATE KEY UPDATE cantidad = p_cantidad;
  END IF;
END$$
DELIMITER ;

-- ============================================================
--  🍸 BARRA — Cocktails (cantidades en ml)
-- ============================================================

-- ── Fenix Spritz ────────────────────────────────────────────
CALL insertar_gramaje('Fenix Spritz', 'Aperol',      45.0);
CALL insertar_gramaje('Fenix Spritz', 'Prosecco',    90.0);
CALL insertar_gramaje('Fenix Spritz', 'Soda',        30.0);
CALL insertar_gramaje('Fenix Spritz', 'Naranja',      1.0);  -- 1 rodaja

-- ── Hartford Mule ───────────────────────────────────────────
CALL insertar_gramaje('Hartford Mule', 'Vodka',          45.0);
CALL insertar_gramaje('Hartford Mule', 'Ginger beer',    90.0);
CALL insertar_gramaje('Hartford Mule', 'Lima',           22.0);  -- ml jugo
CALL insertar_gramaje('Hartford Mule', 'Jarabe jengibre',15.0);
CALL insertar_gramaje('Hartford Mule', 'Menta',           4.0);  -- hojas

-- ── Fuego Tropical ──────────────────────────────────────────
CALL insertar_gramaje('Fuego Tropical', 'Ron blanco',      45.0);
CALL insertar_gramaje('Fuego Tropical', 'Licor maracuyá',  15.0);
CALL insertar_gramaje('Fuego Tropical', 'Lima',            22.0);
CALL insertar_gramaje('Fuego Tropical', 'Jarabe simple',   15.0);
CALL insertar_gramaje('Fuego Tropical', 'Puré maracuyá',   30.0);

-- ── Midnight Espresso ───────────────────────────────────────
CALL insertar_gramaje('Midnight Espresso', 'Vodka',         45.0);
CALL insertar_gramaje('Midnight Espresso', 'Kahlúa',        30.0);
CALL insertar_gramaje('Midnight Espresso', 'Espresso',      30.0);
CALL insertar_gramaje('Midnight Espresso', 'Jarabe simple', 10.0);

-- ── Smoked Old Fashioned ────────────────────────────────────
CALL insertar_gramaje('Smoked Old Fashioned', 'Bourbon',           60.0);
CALL insertar_gramaje('Smoked Old Fashioned', 'Jarabe simple',     10.0);
CALL insertar_gramaje('Smoked Old Fashioned', 'Angostura bitters',  4.0);

-- ── Lavender Gin ────────────────────────────────────────────
CALL insertar_gramaje('Lavender Gin', 'Gin',             45.0);
CALL insertar_gramaje('Lavender Gin', 'Jarabe lavanda',  15.0);
CALL insertar_gramaje('Lavender Gin', 'Limón',           22.0);
CALL insertar_gramaje('Lavender Gin', 'Soda',            60.0);

-- ── Margarita ───────────────────────────────────────────────
CALL insertar_gramaje('Margarita', 'Tequila',    45.0);
CALL insertar_gramaje('Margarita', 'Triple Sec', 22.0);
CALL insertar_gramaje('Margarita', 'Lima',       30.0);
CALL insertar_gramaje('Margarita', 'Sal',         2.0);  -- g borde

-- ── Mojito ──────────────────────────────────────────────────
CALL insertar_gramaje('Mojito', 'Ron blanco',    45.0);
CALL insertar_gramaje('Mojito', 'Lima',          30.0);
CALL insertar_gramaje('Mojito', 'Jarabe simple', 15.0);
CALL insertar_gramaje('Mojito', 'Menta',          8.0);  -- hojas
CALL insertar_gramaje('Mojito', 'Soda',          90.0);

-- ── Negroni ─────────────────────────────────────────────────
CALL insertar_gramaje('Negroni', 'Gin',         30.0);
CALL insertar_gramaje('Negroni', 'Campari',     30.0);
CALL insertar_gramaje('Negroni', 'Vermut rojo', 30.0);

-- ── Old Fashioned ───────────────────────────────────────────
CALL insertar_gramaje('Old Fashioned', 'Bourbon',           60.0);
CALL insertar_gramaje('Old Fashioned', 'Jarabe simple',     10.0);
CALL insertar_gramaje('Old Fashioned', 'Angostura bitters',  4.0);

-- ── Cosmopolitan ────────────────────────────────────────────
CALL insertar_gramaje('Cosmopolitan', 'Vodka citrus', 45.0);
CALL insertar_gramaje('Cosmopolitan', 'Triple Sec',   15.0);
CALL insertar_gramaje('Cosmopolitan', 'Lima',         15.0);
CALL insertar_gramaje('Cosmopolitan', 'Cranberry',    30.0);

-- ── Espresso Martini ────────────────────────────────────────
CALL insertar_gramaje('Espresso Martini', 'Vodka',         45.0);
CALL insertar_gramaje('Espresso Martini', 'Kahlúa',        30.0);
CALL insertar_gramaje('Espresso Martini', 'Espresso',      30.0);
CALL insertar_gramaje('Espresso Martini', 'Jarabe simple', 10.0);

-- ============================================================
--  🍳 COCINA — Recetas (cantidades en gramos / unidades)
-- ============================================================

-- ── Brioche Palta Huevo ─────────────────────────────────────
CALL insertar_gramaje('Brioche Palta Huevo', 'Brioche',     80.0);
CALL insertar_gramaje('Brioche Palta Huevo', 'Palta',       70.0);
CALL insertar_gramaje('Brioche Palta Huevo', 'Huevo',        1.0);
CALL insertar_gramaje('Brioche Palta Huevo', 'Microgreens',  5.0);
CALL insertar_gramaje('Brioche Palta Huevo', 'Aceite oliva', 5.0);

-- ── Bagel Salmón ────────────────────────────────────────────
CALL insertar_gramaje('Bagel Salmón', 'Bagel',          1.0);
CALL insertar_gramaje('Bagel Salmón', 'Salmón ahumado', 80.0);
CALL insertar_gramaje('Bagel Salmón', 'Queso crema',    40.0);
CALL insertar_gramaje('Bagel Salmón', 'Pepino',         20.0);
CALL insertar_gramaje('Bagel Salmón', 'Eneldo',          1.0);
CALL insertar_gramaje('Bagel Salmón', 'Alcaparras',      5.0);

-- ── Ceviche Tártaro ─────────────────────────────────────────
CALL insertar_gramaje('Ceviche Tártaro', 'Salmón fresco',  120.0);
CALL insertar_gramaje('Ceviche Tártaro', 'Palta',           40.0);
CALL insertar_gramaje('Ceviche Tártaro', 'Pepino',          20.0);
CALL insertar_gramaje('Ceviche Tártaro', 'Cebolla morada',  10.0);
CALL insertar_gramaje('Ceviche Tártaro', 'Limón',           10.0);  -- ml
CALL insertar_gramaje('Ceviche Tártaro', 'Aceite oliva',     8.0);

-- ── Sliders Fénix ───────────────────────────────────────────
CALL insertar_gramaje('Sliders Fénix', 'Mini brioche',         3.0);  -- unidades
CALL insertar_gramaje('Sliders Fénix', 'Carne molida',       150.0);
CALL insertar_gramaje('Sliders Fénix', 'Queso mantecoso',     45.0);
CALL insertar_gramaje('Sliders Fénix', 'Cebolla caramelizada',30.0);

-- ── Truffle Fries ───────────────────────────────────────────
CALL insertar_gramaje('Truffle Fries', 'Papas',          200.0);
CALL insertar_gramaje('Truffle Fries', 'Aceite trufa',     5.0);  -- ml
CALL insertar_gramaje('Truffle Fries', 'Parmesano',       15.0);
CALL insertar_gramaje('Truffle Fries', 'Perejil',          2.0);

-- ── Gambas al Ajillo ────────────────────────────────────────
CALL insertar_gramaje('Gambas al Ajillo', 'Camarones',    160.0);
CALL insertar_gramaje('Gambas al Ajillo', 'Ajo',           10.0);
CALL insertar_gramaje('Gambas al Ajillo', 'Aceite oliva',  30.0);  -- ml
CALL insertar_gramaje('Gambas al Ajillo', 'Vino blanco',   20.0);  -- ml
CALL insertar_gramaje('Gambas al Ajillo', 'Guindilla',      2.0);

-- ── Tuna Tartare ────────────────────────────────────────────
CALL insertar_gramaje('Tuna Tartare', 'Atún',         120.0);
CALL insertar_gramaje('Tuna Tartare', 'Aguacate',      40.0);
CALL insertar_gramaje('Tuna Tartare', 'Soja',          10.0);  -- ml
CALL insertar_gramaje('Tuna Tartare', 'Aceite sésamo',  5.0);  -- ml
CALL insertar_gramaje('Tuna Tartare', 'Jengibre',       3.0);
CALL insertar_gramaje('Tuna Tartare', 'Cebollino',      3.0);
CALL insertar_gramaje('Tuna Tartare', 'Sésamo tostado', 2.0);

-- ── Tabla Fénix ─────────────────────────────────────────────
CALL insertar_gramaje('Tabla Fénix', 'Queso',          120.0);
CALL insertar_gramaje('Tabla Fénix', 'Salmón ahumado',  60.0);
CALL insertar_gramaje('Tabla Fénix', 'Jamón serrano',   60.0);
CALL insertar_gramaje('Tabla Fénix', 'Aceitunas',       30.0);
CALL insertar_gramaje('Tabla Fénix', 'Frutos secos',    20.0);
CALL insertar_gramaje('Tabla Fénix', 'Mermelada',       20.0);  -- ml

-- ── Chicken Bites ───────────────────────────────────────────
CALL insertar_gramaje('Chicken Bites', 'Pollo',  160.0);
CALL insertar_gramaje('Chicken Bites', 'Panko',   50.0);
CALL insertar_gramaje('Chicken Bites', 'Huevo',    1.0);
CALL insertar_gramaje('Chicken Bites', 'Harina',  30.0);

-- ============================================================
--  LIMPIAR procedimiento temporal
-- ============================================================
DROP PROCEDURE IF EXISTS `insertar_gramaje`;

SET foreign_key_checks = 1;

-- ============================================================
--  VERIFICACIÓN — Ejecutar para confirmar carga correcta
-- ============================================================
SELECT
  mi.nombre              AS plato_trago,
  inv.nombre             AS ingrediente,
  mr.cantidad            AS cantidad,
  inv.unidad             AS unidad,
  ROUND(inv.precio_costo / NULLIF(inv.capacidad_total,0) * mr.cantidad, 3) AS costo_usd
FROM menu_recetas mr
JOIN menu_items mi  ON mi.id  = mr.menu_item_id
JOIN inventario inv ON inv.id = mr.inventario_id
ORDER BY mi.nombre, inv.nombre;
