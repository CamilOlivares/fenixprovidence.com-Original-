<?php
// ============================================================
//  FÉNIX BAR LOUNGE — Mesas API
//  GET    /api/mesas.php            → listar mesas + resumen
//  GET    /api/mesas.php?resumen=1  → solo conteos por estado
//  POST   /api/mesas.php            → crear nueva mesa
//  PUT    /api/mesas.php?id=X       → editar estado / nombre / zona / capacidad
//  DELETE /api/mesas.php?id=X       → eliminar mesa (solo admin/manager)
// ============================================================
require_once __DIR__ . '/helpers.php';
cors();
requireAuth();
$method = $_SERVER['REQUEST_METHOD'];
$id     = (int)get('id', 0);

if ($method === 'GET') {
    // Auto-migración: agregar garzon_id si la columna no existe aún
    try {
        db()->exec("ALTER TABLE mesas ADD COLUMN garzon_id INT NULL DEFAULT NULL");
    } catch (PDOException $e) { /* columna ya existe */ }

    $resumen = get('resumen');

    if ($resumen) {
        $stmt = db()->query("
            SELECT
                SUM(estado = 'libre')      AS libres,
                SUM(estado = 'ocupada')    AS ocupadas,
                SUM(estado = 'reservada')  AS reservadas,
                SUM(estado = 'bloqueada')  AS bloqueadas,
                COUNT(*)                   AS total
            FROM mesas
        ");
        $row = $stmt->fetch();
        ok([
            'libres'     => (int)$row['libres'],
            'ocupadas'   => (int)$row['ocupadas'],
            'reservadas' => (int)$row['reservadas'],
            'bloqueadas' => (int)$row['bloqueadas'],
            'total'      => (int)$row['total'],
        ]);
    }

    // Lista completa de mesas con comanda activa y garzon asignado
    $stmt = db()->query("
        SELECT m.*,
               m.numero        AS nombre,
               c.id            AS comanda_id,
               c.total         AS comanda_total,
               c.created_at    AS comanda_desde,
               g.id            AS garzon_id,
               g.nombre        AS garzon_nombre,
               g.avatar        AS garzon_avatar
        FROM mesas m
        LEFT JOIN comandas c ON c.mesa_id = m.id
                             AND c.estado IN ('abierta','enviada_cocina','lista')
        LEFT JOIN usuarios g ON g.id = m.garzon_id
        ORDER BY m.zona, m.numero
    ");
    ok($stmt->fetchAll());
}

if ($method === 'POST') {
    requireRole('admin', 'manager');
    $b = body();
    if (empty($b['nombre'])) fail('El nombre de la mesa es requerido');
    $capacidad = isset($b['capacidad']) ? (int)$b['capacidad'] : 2;

    // Mapeo zona: el frontend envía 'regular'|'vip'|'barra'|'terraza'
    // La BD almacena 'Salón'|'VIP'|'Barra'|'Terraza'
    $zonaMap = ['regular'=>'Salón','vip'=>'VIP','barra'=>'Barra','terraza'=>'Terraza'];
    $zonaRaw = strtolower(clean($b['zona'] ?? 'regular'));
    $zona    = $zonaMap[$zonaRaw] ?? clean($b['zona'] ?? 'Salón');

    // El 'nombre' del formulario se guarda en la columna 'numero' (identificador visible)
    $numero  = clean($b['nombre']);

    $stmt = db()->prepare('INSERT INTO mesas (numero, zona, capacidad, estado) VALUES (?,?,?,\'libre\')');
    $stmt->execute([$numero, $zona, $capacidad]);
    $newId = (int)db()->lastInsertId();
    ok(['id' => $newId, 'numero' => $numero], "Mesa '{$numero}' creada");
}

if ($method === 'PUT') {
    if (!$id) fail('ID requerido');
    $b = body();
    $allowed = ['estado', 'nombre', 'zona', 'capacidad', 'garzon_id'];
    $fields = []; $vals = [];

    // Validar estado si se envía
    if (isset($b['estado'])) {
        $estados_validos = ['libre', 'ocupada', 'reservada', 'bloqueada'];
        if (!in_array($b['estado'], $estados_validos)) {
            fail('Estado inválido. Use: ' . implode(', ', $estados_validos));
        }
        // Al liberar la mesa, limpiar garzon automáticamente
        if ($b['estado'] === 'libre') {
            $fields[] = 'garzon_id=?';
            $vals[]   = null;
        }
    }
    $zonaMap = ['regular'=>'Salón','vip'=>'VIP','barra'=>'Barra','terraza'=>'Terraza'];

    foreach ($allowed as $f) {
        if (array_key_exists($f, $b)) {
            if ($f === 'nombre') {
                $fields[] = 'numero=?';
                $vals[]   = clean($b['nombre']);
            } elseif ($f === 'zona') {
                $fields[] = 'zona=?';
                $zonaRaw  = strtolower(clean($b['zona']));
                $vals[]   = $zonaMap[$zonaRaw] ?? clean($b['zona']);
            } elseif ($f === 'garzon_id') {
                // Solo aplicar si no fue ya seteado por la lógica de libre
                if (!($b['estado'] ?? null === 'libre')) {
                    $fields[] = 'garzon_id=?';
                    $vals[]   = $b['garzon_id'] ? (int)$b['garzon_id'] : null;
                }
            } else {
                $fields[] = "$f=?";
                $vals[]   = $b[$f];
            }
        }
    }
    if (!$fields) fail('Nada que actualizar');
    $vals[] = $id;
    db()->prepare('UPDATE mesas SET ' . implode(',', $fields) . ' WHERE id=?')->execute($vals);
    ok(null, 'Mesa actualizada');
}

if ($method === 'DELETE') {
    requireRole('admin', 'manager');
    if (!$id) fail('ID requerido');
    // No eliminar si tiene comandas abiertas
    $check = db()->prepare("SELECT COUNT(*) FROM comandas WHERE mesa_id=? AND estado NOT IN ('cobrada','cancelada')");
    $check->execute([$id]);
    if ((int)$check->fetchColumn() > 0) fail('La mesa tiene comandas activas. Ciérralas primero.');
    db()->prepare('DELETE FROM mesas WHERE id=?')->execute([$id]);
    ok(null, 'Mesa eliminada');
}

fail('Método no permitido', 405);
