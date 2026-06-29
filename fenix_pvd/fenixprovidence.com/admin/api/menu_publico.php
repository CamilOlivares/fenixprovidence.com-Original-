<?php
// ============================================================
//  FÉNIX — Menú público (sin autenticación)
//  GET /api/menu_publico.php → categorías + ítems activos
// ============================================================
require_once __DIR__ . '/helpers.php';
cors();

if ($_SERVER['REQUEST_METHOD'] !== 'GET') fail('Solo GET', 405);

$cats = db()->query(
    'SELECT id, nombre FROM menu_categorias ORDER BY orden ASC, nombre ASC'
)->fetchAll();

try {
    $items = db()->query(
        'SELECT id, nombre, descripcion, precio, categoria_id, imagen,
                COALESCE(activo,1) AS activo
         FROM menu_items
         WHERE COALESCE(activo,1) = 1
         ORDER BY nombre ASC'
    )->fetchAll();
} catch (PDOException $e) {
    $items = db()->query(
        'SELECT id, nombre, descripcion, precio, categoria_id,
                NULL AS imagen, 1 AS activo
         FROM menu_items ORDER BY nombre ASC'
    )->fetchAll();
}

$menu = [];
foreach ($cats as $cat) {
    $its = array_values(array_filter($items, fn($i) => (int)$i['categoria_id'] === (int)$cat['id']));
    if ($its) $menu[] = ['id' => $cat['id'], 'nombre' => $cat['nombre'], 'items' => $its];
}

ok($menu);
