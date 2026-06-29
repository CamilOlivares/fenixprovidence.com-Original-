<?php
// ============================================================
//  FÉNIX BAR LOUNGE — Usuarios / Personal
//  GET    /api/usuarios.php                    → listar activos
//  GET    /api/usuarios.php?id=X               → detalle
//  POST   /api/usuarios.php                    → crear
//  PUT    /api/usuarios.php?id=X               → editar
//  DELETE /api/usuarios.php?id=X               → dar de baja
//
//  Anotaciones de personal:
//  GET    /api/usuarios.php?action=anotaciones&usuario_id=X
//  POST   /api/usuarios.php?action=anotaciones
//  DELETE /api/usuarios.php?action=anotaciones&id=X
// ============================================================
require_once __DIR__ . '/helpers.php';
cors();

// GET (listar/leer) es accesible para cualquier usuario autenticado
// POST/PUT/DELETE requieren roles elevados (se verifican dentro de cada bloque)
$me     = requireAuth();
$method = $_SERVER['REQUEST_METHOD'];
$id     = (int)get('id', 0);
$action = get('action', '');

// ── Anotaciones de personal ───────────────────────────────────
if ($action === 'anotaciones') {

    if ($method === 'GET') {
        $uid = (int)get('usuario_id', 0);
        if (!$uid) fail('usuario_id requerido');
        $rows = db()->prepare(
            'SELECT a.id, a.tipo, a.texto, a.created_at,
                    u.nombre AS creado_por
             FROM anotaciones_personal a
             LEFT JOIN usuarios u ON u.id = a.creado_por
             WHERE a.usuario_id = ?
             ORDER BY a.created_at DESC'
        );
        $rows->execute([$uid]);
        ok($rows->fetchAll());
    }

    if ($method === 'POST') {
        $b = body();
        if (empty($b['usuario_id']) || empty($b['tipo']) || empty($b['texto'])) {
            fail('Campos requeridos: usuario_id, tipo, texto');
        }
        $stmt = db()->prepare(
            'INSERT INTO anotaciones_personal (usuario_id, tipo, texto, creado_por) VALUES (?,?,?,?)'
        );
        $stmt->execute([(int)$b['usuario_id'], $b['tipo'], clean($b['texto']), $me['id']]);
        ok(['id' => db()->lastInsertId()], 'Anotación guardada');
    }

    if ($method === 'DELETE') {
        $aid = (int)get('id', 0);
        if (!$aid) fail('ID requerido');
        requireRole('admin');
        db()->prepare('DELETE FROM anotaciones_personal WHERE id=?')->execute([$aid]);
        ok(null, 'Anotación eliminada');
    }

    fail('Método no permitido para anotaciones', 405);
}

// ── GET ───────────────────────────────────────────────────────
if ($method === 'GET') {
    $esAdmin = in_array($me['rol'], ['admin', 'manager'], true);

    // Admins/managers ven todos los campos. Otros roles solo ven lo necesario para asignaciones.
    $COLS = $esAdmin
        ? 'id, nombre, email, rol, cargo, avatar, activo,
           telefono, turno, contrato, salario, fecha_ingreso, observaciones, created_at'
        : 'id, nombre, rol, cargo, avatar, activo';

    if ($id) {
        $stmt = db()->prepare("SELECT $COLS FROM usuarios WHERE id=?");
        $stmt->execute([$id]);
        $row = $stmt->fetch();
        if (!$row) fail('Usuario no encontrado', 404);
        ok($row);
    }

    $soloActivos = (get('todos', '') !== '1');
    if ($soloActivos) {
        $rows = db()->query("SELECT $COLS FROM usuarios WHERE activo=1 ORDER BY nombre")->fetchAll();
    } else {
        // Solo admins/managers pueden ver inactivos
        if (!$esAdmin) fail('Sin permiso para ver inactivos', 403);
        $rows = db()->query("SELECT $COLS FROM usuarios ORDER BY activo DESC, nombre")->fetchAll();
    }
    ok($rows);
}

// ── POST — crear ──────────────────────────────────────────────
if ($method === 'POST') {
    requireRole('admin');
    $b = body();
    foreach (['nombre','email','password','rol'] as $f) {
        if (empty($b[$f])) fail("Campo requerido: $f");
    }
    $hash     = password_hash($b['password'], PASSWORD_BCRYPT, ['cost' => 12]);
    $initials = strtoupper(
        implode('', array_map(fn($w) => $w[0], array_slice(explode(' ', trim($b['nombre'])), 0, 2)))
    );
    $stmt = db()->prepare(
        'INSERT INTO usuarios
           (nombre, email, password, rol, cargo, avatar,
            telefono, turno, contrato, salario, fecha_ingreso, observaciones)
         VALUES (?,?,?,?,?,?,?,?,?,?,?,?)'
    );
    $stmt->execute([
        clean($b['nombre']),
        strtolower(trim($b['email'])),
        $hash,
        $b['rol'],
        clean($b['cargo'] ?? ''),
        $initials,
        clean($b['telefono']    ?? ''),
        $b['turno']    ?? null,
        $b['contrato'] ?? null,
        !empty($b['salario'])       ? (float)$b['salario']       : null,
        !empty($b['fecha_ingreso']) ? $b['fecha_ingreso']         : null,
        clean($b['observaciones'] ?? ''),
    ]);
    ok(['id' => db()->lastInsertId()], 'Personal creado');
}

// ── PUT — editar ──────────────────────────────────────────────
if ($method === 'PUT') {
    requireRole('admin');
    if (!$id) fail('ID requerido');
    $b = body();
    $fields = []; $vals = [];

    $map = [
        'nombre'       => fn($v) => clean($v),
        'email'        => fn($v) => strtolower(trim($v)),
        'rol'          => fn($v) => $v,
        'cargo'        => fn($v) => clean($v),
        'telefono'     => fn($v) => clean($v),
        'turno'        => fn($v) => $v,
        'contrato'     => fn($v) => $v,
        'salario'      => fn($v) => (float)$v,
        'fecha_ingreso'=> fn($v) => $v,
        'observaciones'=> fn($v) => clean($v),
    ];
    foreach ($map as $col => $fn) {
        if (isset($b[$col]) && $b[$col] !== '') {
            $fields[] = "$col=?";
            $vals[]   = $fn($b[$col]);
        }
    }
    if (isset($b['activo'])) { $fields[] = 'activo=?'; $vals[] = (int)(bool)$b['activo']; }
    if (!empty($b['password'])) {
        $fields[] = 'password=?';
        $vals[]   = password_hash($b['password'], PASSWORD_BCRYPT, ['cost'=>12]);
    }
    if (!$fields) fail('Nada que actualizar');
    $vals[] = $id;
    db()->prepare('UPDATE usuarios SET ' . implode(',', $fields) . ' WHERE id=?')->execute($vals);
    ok(null, 'Personal actualizado');
}

// ── DELETE — dar de baja ──────────────────────────────────────
if ($method === 'DELETE') {
    requireRole('admin');
    if (!$id) fail('ID requerido');
    db()->prepare('UPDATE usuarios SET activo=0 WHERE id=?')->execute([$id]);
    ok(null, 'Personal dado de baja');
}

fail('Método no permitido', 405);
