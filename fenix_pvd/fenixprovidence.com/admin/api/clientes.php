<?php
require_once __DIR__ . '/helpers.php';
cors();
requireAuth();
$method = $_SERVER['REQUEST_METHOD'];
$id     = (int)get('id', 0);

if ($method === 'GET') {
    if ($id) {
        $stmt = db()->prepare('SELECT * FROM clientes WHERE id=?');
        $stmt->execute([$id]);
        $c = $stmt->fetch();
        if (!$c) fail('No encontrado',404);
        $anot = db()->prepare('SELECT a.*,u.nombre AS autor FROM clientes_anotaciones a LEFT JOIN usuarios u ON u.id=a.usuario_id WHERE a.cliente_id=? ORDER BY a.created_at DESC');
        $anot->execute([$id]);
        $c['anotaciones'] = $anot->fetchAll();
        ok($c);
    }
    ok(db()->query('SELECT * FROM clientes WHERE activo=1 ORDER BY nombre')->fetchAll());
}

if ($method === 'POST') {
    $b = body();
    if (!empty($b['anotacion'])) {
        requireAuth();
        $me = sessionUser();
        $stmt = db()->prepare('INSERT INTO clientes_anotaciones (cliente_id,texto,usuario_id) VALUES (?,?,?)');
        $stmt->execute([$b['cliente_id'],$b['anotacion'],$me['id']]);
        ok(['id'=>db()->lastInsertId()],'Anotación guardada');
    }
    if (empty($b['nombre'])) fail('nombre requerido');
    $stmt = db()->prepare('INSERT INTO clientes (nombre,email,telefono,categoria,notas) VALUES (?,?,?,?,?)');
    $stmt->execute([clean($b['nombre']),clean($b['email']??''),clean($b['telefono']??''),$b['categoria']??'nuevo',clean($b['notas']??'')]);
    ok(['id'=>db()->lastInsertId()],'Cliente creado');
}

if ($method === 'PUT') {
    if (!$id) fail('ID requerido');
    $b = body();
    $allowed = ['nombre','email','telefono','categoria','visitas','gasto_total','notas','activo'];
    $fields=[]; $vals=[];
    foreach ($allowed as $f) {
        if (array_key_exists($f,$b)) { $fields[]="$f=?"; $vals[]=in_array($f,['nombre','email','telefono','notas'])?clean((string)$b[$f]):$b[$f]; }
    }
    if (!$fields) fail('Nada que actualizar');
    $vals[]=$id;
    db()->prepare('UPDATE clientes SET '.implode(',',$fields).' WHERE id=?')->execute($vals);
    ok(null,'Cliente actualizado');
}

fail('Método no permitido',405);
