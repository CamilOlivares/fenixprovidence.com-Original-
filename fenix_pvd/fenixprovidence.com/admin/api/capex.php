<?php
// ============================================================
//  GET    /api/capex.php
//  POST   /api/capex.php
//  PUT    /api/capex.php?id=X
//  DELETE /api/capex.php?id=X  (solo admin)
// ============================================================
require_once __DIR__ . '/helpers.php';
cors();
$me     = requireAuth();
$method = $_SERVER['REQUEST_METHOD'];
$id     = (int)get('id', 0);

if ($method === 'GET') {
    $rows = db()->query(
        'SELECT c.*, u.nombre AS usuario_nombre
         FROM capex c LEFT JOIN usuarios u ON u.id=c.usuario_id
         ORDER BY c.estado, c.fecha_estimada'
    )->fetchAll();
    ok($rows);
}

if ($method === 'POST') {
    requireRole('admin','manager');
    $b = body();
    if (empty($b['item'])) fail('item requerido');
    $stmt = db()->prepare('INSERT INTO capex
        (item,categoria,presupuesto,`real`,estado,proveedor,fecha_estimada,observaciones,usuario_id)
        VALUES (?,?,?,?,?,?,?,?,?)');
    $stmt->execute([
        clean($b['item']),
        clean($b['categoria']     ?? ''),
        $b['presupuesto']         ?? 0,
        $b['real']                ?? 0,
        $b['estado']              ?? 'pendiente',
        clean($b['proveedor']     ?? ''),
        $b['fecha_estimada']      ?? null,
        clean($b['observaciones'] ?? ''),
        $me['id'],
    ]);
    ok(['id' => db()->lastInsertId()],'Item CAPEX creado');
}

if ($method === 'PUT') {
    requireRole('admin','manager');
    if (!$id) fail('ID requerido');
    $b = body();
    $allowed = ['item','categoria','presupuesto','real','estado','proveedor','fecha_estimada','observaciones'];
    // 'real' es palabra reservada en MySQL → requiere backticks
    $reserved = ['real'];
    $fields=[]; $vals=[];
    foreach ($allowed as $f) {
        if (array_key_exists($f, $b)) {
            $col      = in_array($f, $reserved) ? "`$f`" : $f;
            $fields[] = "$col=?";
            $vals[]   = in_array($f,['item','categoria','proveedor','observaciones']) ? clean((string)$b[$f]) : $b[$f];
        }
    }
    if (!$fields) fail('Nada que actualizar');
    $vals[] = $id;
    db()->prepare('UPDATE capex SET '.implode(',',$fields).' WHERE id=?')->execute($vals);
    ok(null,'Item actualizado');
}

if ($method === 'DELETE') {
    requireRole('admin');
    if (!$id) fail('ID requerido');
    db()->prepare('DELETE FROM capex WHERE id=?')->execute([$id]);
    ok(null,'Item eliminado');
}

fail('Método no permitido',405);
