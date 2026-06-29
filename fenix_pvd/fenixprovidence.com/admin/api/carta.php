<?php
// ============================================================
//  FÉNIX — Carta pública (sin autenticación)
//  GET /api/carta.php?mesa=M1
//  Devuelve: info de mesa + garzon, menú agrupado, promociones
// ============================================================
require_once __DIR__ . '/helpers.php';
cors();

if ($_SERVER['REQUEST_METHOD'] !== 'GET') fail('Solo GET', 405);

$mesaNum = trim(get('mesa', ''));
if (!$mesaNum) fail('Parámetro ?mesa= requerido');

// ── Mesa + garzon ──────────────────────────────────────────
$stmt = db()->prepare("
    SELECT m.id, m.numero, m.zona, m.estado, m.capacidad,
           g.nombre AS garzon_nombre,
           g.avatar AS garzon_avatar,
           g.id     AS garzon_id
    FROM mesas m
    LEFT JOIN usuarios g ON g.id = m.garzon_id
    WHERE m.numero = ?
    LIMIT 1
");
$stmt->execute([$mesaNum]);
$mesa = $stmt->fetch();
if (!$mesa) fail('Mesa no encontrada', 404);

// ── Menú agrupado por categoría (ítems activos) ───────────
$cats = db()->query(
    "SELECT id, nombre FROM menu_categorias ORDER BY orden ASC, nombre ASC"
)->fetchAll();

// Columnas opcionales: 'activo' e 'imagen' pueden no existir.
// Se prueban de más completa a más básica para máxima compatibilidad.
try {
    // Intento 1: con imagen + activo
    $items = db()->query("
        SELECT mi.id, mi.nombre, mi.descripcion, mi.precio,
               mi.categoria_id, mi.imagen,
               COALESCE(mi.activo, 1) AS activo
        FROM menu_items mi
        WHERE COALESCE(mi.activo, 1) = 1
        ORDER BY mi.nombre ASC
    ")->fetchAll();
} catch (PDOException $e) {
    try {
        // Intento 2: sin imagen, con activo
        $items = db()->query("
            SELECT mi.id, mi.nombre, mi.descripcion, mi.precio,
                   mi.categoria_id, NULL AS imagen,
                   COALESCE(mi.activo, 1) AS activo
            FROM menu_items mi
            WHERE COALESCE(mi.activo, 1) = 1
            ORDER BY mi.nombre ASC
        ")->fetchAll();
    } catch (PDOException $e2) {
        // Intento 3: query mínima garantizada
        $items = db()->query("
            SELECT mi.id, mi.nombre, mi.descripcion, mi.precio,
                   mi.categoria_id, NULL AS imagen, 1 AS activo
            FROM menu_items mi
            ORDER BY mi.nombre ASC
        ")->fetchAll();
    }
}

$menu = [];
foreach ($cats as $cat) {
    $catItems = array_values(array_filter($items, fn($i) => (int)$i['categoria_id'] === (int)$cat['id']));
    if (!empty($catItems)) {
        $menu[] = ['id' => $cat['id'], 'nombre' => $cat['nombre'], 'items' => $catItems];
    }
}

// ── Promociones activas ────────────────────────────────────
$promos = [];
try {
    $promos = db()->query("
        SELECT nombre, descripcion, descuento, tipo, fecha_fin
        FROM descuentos
        WHERE activo = 1
          AND (fecha_fin IS NULL OR fecha_fin >= CURDATE())
        ORDER BY created_at DESC
        LIMIT 6
    ")->fetchAll();
} catch (PDOException $e) { /* tabla no disponible */ }

ok([
    'mesa'        => $mesa,
    'menu'        => $menu,
    'promociones' => $promos,
]);
