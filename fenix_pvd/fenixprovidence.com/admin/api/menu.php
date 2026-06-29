<?php
// ============================================================
//  GET    /api/menu.php                     → todos los ítems
//  GET    /api/menu.php?categoria_id=X      → ítems por categoría
//  GET    /api/menu.php?scope=categorias    → lista categorías
//  POST   /api/menu.php                     → crear ítem
//  POST   /api/menu.php?scope=categorias    → crear categoría
//  PUT    /api/menu.php?id=X               → actualizar ítem
//  PUT    /api/menu.php?id=X&scope=categorias → actualizar categoría
//  DELETE /api/menu.php?id=X               → eliminar ítem (admin)
// ============================================================
require_once __DIR__ . '/helpers.php';
cors();
$me     = requireAuth();
$method = $_SERVER['REQUEST_METHOD'];
$id     = (int)get('id', 0);
$scope  = get('scope', 'items'); // 'items' | 'categorias'

// ── CATEGORÍAS ───────────────────────────────────────────────
if ($scope === 'categorias') {

    if ($method === 'GET') {
        $rows = db()->query('SELECT * FROM menu_categorias ORDER BY orden ASC, nombre ASC')->fetchAll();
        ok($rows);
    }

    if ($method === 'POST') {
        requireRole('admin');
        $b = body();
        if (empty($b['nombre'])) fail('nombre requerido');
        $stmt = db()->prepare('INSERT INTO menu_categorias (nombre, orden) VALUES (?,?)');
        $stmt->execute([clean($b['nombre']), (int)($b['orden'] ?? 0)]);
        ok(['id' => db()->lastInsertId()], 'Categoría creada');
    }

    if ($method === 'PUT') {
        requireRole('admin');
        if (!$id) fail('ID requerido');
        $b = body();
        $allowed = ['nombre','orden'];
        $fields=[]; $vals=[];
        foreach ($allowed as $f) {
            if (!array_key_exists($f, $b)) continue;
            $fields[] = "$f=?";
            $vals[]   = $f === 'nombre' ? clean((string)$b[$f]) : (int)$b[$f];
        }
        if (!$fields) fail('Nada que actualizar');
        $vals[] = $id;
        db()->prepare('UPDATE menu_categorias SET '.implode(',',$fields).' WHERE id=?')->execute($vals);
        ok(null, 'Categoría actualizada');
    }

    if ($method === 'DELETE') {
        requireRole('admin');
        if (!$id) fail('ID requerido');
        db()->prepare('DELETE FROM menu_categorias WHERE id=?')->execute([$id]);
        ok(null, 'Categoría eliminada');
    }

    fail('Método no permitido', 405);
}

// ── Auto-migración: columna 'imagen' en menu_items ───────────
try {
    db()->exec("ALTER TABLE menu_items ADD COLUMN imagen VARCHAR(500) NULL DEFAULT NULL");
} catch (PDOException $e) { /* columna ya existe */ }

// ── ÍTEMS ────────────────────────────────────────────────────
if ($method === 'GET') {
    $cat_id = get('categoria_id');
    $sql = 'SELECT mi.*, mc.nombre AS categoria_nombre
            FROM menu_items mi
            LEFT JOIN menu_categorias mc ON mc.id = mi.categoria_id
            WHERE 1=1';
    $params = [];
    if ($cat_id !== null) {
        $sql .= ' AND mi.categoria_id = :cat_id';
        $params[':cat_id'] = (int)$cat_id;
    }
    if ($id) {
        $sql .= ' AND mi.id = :id';
        $params[':id'] = $id;
    }
    $sql .= ' ORDER BY mc.orden ASC, mi.nombre ASC';
    $stmt = db()->prepare($sql);
    $stmt->execute($params);
    ok($stmt->fetchAll());
}

if ($method === 'POST') {
    requireRole('admin');
    $b = body();
    if (empty($b['nombre']))       fail('nombre requerido');
    if (empty($b['categoria_id'])) fail('categoria_id requerido');
    if (!isset($b['precio']))      fail('precio requerido');
    $stmt = db()->prepare('INSERT INTO menu_items
        (categoria_id, nombre, descripcion, precio, costo, destino, disponible, imagen)
        VALUES (?,?,?,?,?,?,?,?)');
    $stmt->execute([
        (int)$b['categoria_id'],
        clean($b['nombre']),
        clean($b['descripcion'] ?? ''),
        (float)$b['precio'],
        (float)($b['costo'] ?? 0),
        in_array($b['destino'] ?? '', ['cocina','barra']) ? $b['destino'] : 'cocina',
        isset($b['disponible']) ? (int)(bool)$b['disponible'] : 1,
        !empty($b['imagen']) ? trim($b['imagen']) : null,
    ]);
    ok(['id' => db()->lastInsertId()], 'Ítem creado');
}

if ($method === 'PUT') {
    if (!$id) fail('ID requerido');
    requireRole('admin');
    $b = body();
    $allowed = ['nombre','descripcion','precio','costo','destino','disponible','categoria_id','imagen'];
    $fields=[]; $vals=[];
    foreach ($allowed as $f) {
        if (!array_key_exists($f, $b)) continue;
        $fields[] = "$f=?";
        if (in_array($f, ['nombre','descripcion'])) {
            $vals[] = clean((string)$b[$f]);
        } elseif ($f === 'imagen') {
            $vals[] = !empty($b[$f]) ? trim((string)$b[$f]) : null;
        } elseif ($f === 'destino') {
            $vals[] = in_array($b[$f], ['cocina','barra']) ? $b[$f] : 'cocina';
        } elseif ($f === 'disponible') {
            $vals[] = (int)(bool)$b[$f];
        } elseif (in_array($f, ['precio','costo'])) {
            $vals[] = (float)$b[$f];
        } else {
            $vals[] = $b[$f];
        }
    }
    if (!$fields) fail('Nada que actualizar');
    $vals[] = $id;
    db()->prepare('UPDATE menu_items SET '.implode(',',$fields).' WHERE id=?')->execute($vals);
    ok(null, 'Ítem actualizado');
}

if ($method === 'DELETE') {
    requireRole('admin');
    if (!$id) fail('ID requerido');
    db()->prepare('DELETE FROM menu_items WHERE id=?')->execute([$id]);
    ok(null, 'Ítem eliminado');
}

fail('Método no permitido', 405);
