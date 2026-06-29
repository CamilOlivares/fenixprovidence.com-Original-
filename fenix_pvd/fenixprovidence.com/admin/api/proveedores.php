<?php
// ============================================================
//  GET    /api/proveedores.php
//  POST   /api/proveedores.php
//  PUT    /api/proveedores.php?id=X
//  DELETE /api/proveedores.php?id=X  (solo admin)
// ============================================================
require_once __DIR__ . '/helpers.php';
cors();
$me     = requireAuth();
$method = $_SERVER['REQUEST_METHOD'];
$id     = (int)get('id', 0);

if ($method === 'GET') {
    $cat    = get('categoria', '');
    $tier   = get('precio_tier', '');
    $activo = get('activo', '1');

    $sql    = 'SELECT * FROM proveedores WHERE 1=1';
    $params = [];

    if ($cat)              { $sql .= ' AND categoria = :cat';  $params[':cat']    = $cat; }
    if ($tier)             { $sql .= ' AND precio_tier = :tier'; $params[':tier'] = $tier; }
    if ($activo !== 'all') { $sql .= ' AND activo = :activo';  $params[':activo'] = (int)$activo; }

    $sql .= ' ORDER BY categoria, tipo DESC, nombre';

    $stmt = db()->prepare($sql);
    $stmt->execute($params);
    ok($stmt->fetchAll());
}

if ($method === 'POST') {
    requireRole('admin','manager');
    $b = body();
    if (empty($b['nombre']))    fail('nombre requerido');
    if (empty($b['categoria'])) fail('categoria requerida');

    $stmt = db()->prepare('INSERT INTO proveedores
        (nombre,categoria,descripcion,uso_en,precio_tier,tipo,direccion,email,telefono,web,instagram,tiempo_respuesta,contacto,notas)
        VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?)');
    $stmt->execute([
        clean($b['nombre']),
        clean($b['categoria']),
        clean($b['descripcion']     ?? ''),
        clean($b['uso_en']          ?? ''),
        $b['precio_tier']           ?? 'medio',
        $b['tipo']                  ?? 'relacion_comercial',
        clean($b['direccion']       ?? ''),
        clean($b['email']           ?? ''),
        clean($b['telefono']        ?? ''),
        clean($b['web']             ?? ''),
        clean($b['instagram']       ?? ''),
        clean($b['tiempo_respuesta']?? ''),
        clean($b['contacto']        ?? ''),
        clean($b['notas']           ?? ''),
    ]);
    ok(['id' => db()->lastInsertId()], 'Proveedor creado');
}

if ($method === 'PUT') {
    requireRole('admin','manager');
    if (!$id) fail('ID requerido');
    $b = body();
    $allowed  = ['nombre','categoria','descripcion','uso_en','precio_tier','tipo','direccion','email','telefono','web','instagram','tiempo_respuesta','contacto','notas','activo'];
    $textCols = ['nombre','categoria','descripcion','uso_en','direccion','email','telefono','web','instagram','tiempo_respuesta','contacto','notas'];
    $fields   = []; $vals = [];
    foreach ($allowed as $f) {
        if (array_key_exists($f, $b)) {
            $fields[] = "$f=?";
            $vals[]   = in_array($f, $textCols) ? clean((string)$b[$f]) : $b[$f];
        }
    }
    if (!$fields) fail('Nada que actualizar');
    $vals[] = $id;
    db()->prepare('UPDATE proveedores SET '.implode(',',$fields).' WHERE id=?')->execute($vals);
    ok(null, 'Proveedor actualizado');
}

if ($method === 'DELETE') {
    requireRole('admin');
    if (!$id) fail('ID requerido');
    db()->prepare('DELETE FROM proveedores WHERE id=?')->execute([$id]);
    ok(null, 'Proveedor eliminado');
}

fail('Método no permitido', 405);
