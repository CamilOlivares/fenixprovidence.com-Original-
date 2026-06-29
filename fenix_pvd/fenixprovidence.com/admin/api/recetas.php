<?php
// ============================================================
//  GET    /api/recetas.php               → todas las recetas con costeo
//  GET    /api/recetas.php?scope=quiebre → solo items en riesgo de stock
//  GET    /api/recetas.php?id=X          → receta específica
//  POST   /api/recetas.php               → crear/reemplazar receta de un menu_item
//  PUT    /api/recetas.php?id=X          → actualizar línea de receta
//  DELETE /api/recetas.php?id=X          → eliminar línea de receta
// ============================================================
require_once __DIR__ . '/helpers.php';
cors();
requireAuth();

$method = $_SERVER['REQUEST_METHOD'];
$id     = (int)get('id', 0);
$scope  = get('scope', '');

// ─────────────────────────────────────────────────────────────
//  GET — Listado con costeo calculado dinámicamente
// ─────────────────────────────────────────────────────────────
if ($method === 'GET') {

    // Obtener todos los menu_items que tienen receta
    $sql = "
        SELECT DISTINCT
            mi.id            AS item_id,
            mi.nombre        AS nombre,
            mi.precio        AS precio,
            mi.disponible    AS disponible,
            mc.nombre        AS categoria
        FROM menu_items mi
        JOIN menu_recetas mr ON mr.menu_item_id = mi.id
        JOIN menu_categorias mc ON mc.id = mi.categoria_id
    ";
    if ($id) { $sql .= " WHERE mi.id = $id"; }
    $sql .= " ORDER BY mc.nombre, mi.nombre";

    $items = db()->query($sql)->fetchAll(PDO::FETCH_ASSOC);

    // Para cada item, calcular costo desde ingredientes
    $stmtIng = db()->prepare("
        SELECT
            inv.id            AS inventario_id,
            inv.nombre        AS nombre,
            mr.cantidad       AS cantidad,
            inv.unidad        AS unidad,
            inv.stock_actual  AS stock_actual,
            inv.stock_minimo  AS stock_minimo,
            inv.precio_costo  AS precio_costo,
            inv.capacidad_total AS capacidad_total
        FROM menu_recetas mr
        JOIN inventario inv ON inv.id = mr.inventario_id
        WHERE mr.menu_item_id = ?
        ORDER BY inv.nombre
    ");

    $result = [];

    foreach ($items as $it) {
        $stmtIng->execute([$it['item_id']]);
        $ings = $stmtIng->fetchAll(PDO::FETCH_ASSOC);

        $costoReceta    = 0;
        $porcionesMin   = PHP_INT_MAX;
        $enQuiebre      = false; // stock < cantidad (no alcanza ni 1 servicio)
        $enAlerta       = false; // stock < stock_minimo

        $ingredientesDet = [];

        foreach ($ings as $ing) {
            $cap    = (float)$ing['capacidad_total'];
            $cost   = (float)$ing['precio_costo'];
            $cant   = (float)$ing['cantidad'];
            $stock  = (float)$ing['stock_actual'];
            $minimo = (float)$ing['stock_minimo'];

            // Costo por unidad (ml / g / unidad)
            $costUnit = ($cap > 0) ? ($cost / $cap) : $cost;
            // Costo de este ingrediente en la receta
            $costoIng = round($costUnit * $cant, 4);
            $costoReceta += $costoIng;

            // Porciones posibles con el stock actual
            $porcPosibles = ($cant > 0) ? (int)floor($stock / $cant) : 999;
            if ($porcPosibles < $porcionesMin) $porcionesMin = $porcPosibles;

            if ($stock < $cant)   $enQuiebre = true;
            if ($stock < $minimo) $enAlerta  = true;

            $ingredientesDet[] = [
                'inventario_id'    => (int)$ing['inventario_id'],
                'nombre'           => $ing['nombre'],
                'cantidad'         => (float)$ing['cantidad'],
                'unidad'           => $ing['unidad'],
                'stock_actual'     => (float)$ing['stock_actual'],
                'stock_minimo'     => (float)$ing['stock_minimo'],
                'costo_ingrediente'=> round($costoIng, 2),
                'porciones_posibles'=> $porcPosibles,
                'en_quiebre'       => $stock < $cant,
                'en_alerta'        => $stock < $minimo,
            ];
        }

        if ($porcionesMin === PHP_INT_MAX) $porcionesMin = 0;

        $precio  = (float)$it['precio'];
        $margen  = round($precio - $costoReceta, 2);
        $costoPct= $precio > 0 ? round(($costoReceta / $precio) * 100, 1) : 0;

        $entry = [
            'id'                   => (int)$it['item_id'],
            'nombre'               => $it['nombre'],
            'categoria'            => $it['categoria'],
            'precio'               => $precio,
            'costo_receta'         => round($costoReceta, 2),
            'margen'               => $margen,
            'costo_pct'            => $costoPct,
            'porciones_disponibles'=> $porcionesMin,
            'en_quiebre'           => $enQuiebre,
            'en_alerta'            => $enAlerta,
            'ingredientes'         => $ingredientesDet,
        ];

        // Filtrar si scope=quiebre
        if ($scope === 'quiebre') {
            if ($enQuiebre || $enAlerta) $result[] = $entry;
        } else {
            $result[] = $entry;
        }
    }

    ok($result);
}

// ─────────────────────────────────────────────────────────────
//  POST — Crear/reemplazar receta de un menu_item
//  Body: { menu_item_id: X, ingredientes: [{inventario_id, cantidad}, ...] }
// ─────────────────────────────────────────────────────────────
if ($method === 'POST') {
    requireRole('admin','manager');
    $b = body();

    $menuItemId = (int)($b['menu_item_id'] ?? 0);
    if (!$menuItemId) fail('menu_item_id requerido');

    $ingredientes = $b['ingredientes'] ?? [];
    if (empty($ingredientes)) fail('ingredientes requerido');

    // Reemplazar receta completa
    db()->prepare('DELETE FROM menu_recetas WHERE menu_item_id=?')->execute([$menuItemId]);

    $stmt = db()->prepare('INSERT INTO menu_recetas (menu_item_id, inventario_id, cantidad) VALUES (?,?,?)');
    foreach ($ingredientes as $ing) {
        $invId = (int)($ing['inventario_id'] ?? 0);
        $cant  = (float)($ing['cantidad'] ?? 0);
        if (!$invId || $cant <= 0) continue;
        $stmt->execute([$menuItemId, $invId, $cant]);
    }

    ok(null, 'Receta guardada');
}

// ─────────────────────────────────────────────────────────────
//  PUT — Actualizar cantidad de una línea de receta
//  ?id=X  Body: { cantidad: X }
// ─────────────────────────────────────────────────────────────
if ($method === 'PUT') {
    requireRole('admin','manager');
    if (!$id) fail('ID requerido');
    $b = body();
    if (!isset($b['cantidad'])) fail('cantidad requerida');
    db()->prepare('UPDATE menu_recetas SET cantidad=? WHERE id=?')->execute([(float)$b['cantidad'], $id]);
    ok(null, 'Línea actualizada');
}

// ─────────────────────────────────────────────────────────────
//  DELETE — Eliminar una línea de receta
// ─────────────────────────────────────────────────────────────
if ($method === 'DELETE') {
    requireRole('admin','manager');
    if (!$id) fail('ID requerido');
    db()->prepare('DELETE FROM menu_recetas WHERE id=?')->execute([$id]);
    ok(null, 'Línea eliminada');
}

fail('Método no permitido', 405);
