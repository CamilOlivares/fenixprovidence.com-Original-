<?php
// ============================================================
//  FÉNIX BAR LOUNGE — Reservas
//  POST /api/reservas.php          → crear reserva (público)
//  GET  /api/reservas.php          → listar reservas (admin)
//  PUT  /api/reservas.php?id=X     → actualizar estado (admin)
// ============================================================
require_once __DIR__ . '/helpers.php';
cors();

$method = $_SERVER['REQUEST_METHOD'];
$id     = (int)get('id', 0);

// ── POST — crear reserva (público, sin autenticación) ─────────
if ($method === 'POST') {
    $b = body();
    if (empty($b['nombre']) || empty($b['fecha']) || empty($b['hora']) || empty($b['personas'])) {
        fail('Campos requeridos: nombre, fecha, hora, personas');
    }
    // Validar fecha no sea pasado
    if ($b['fecha'] < date('Y-m-d')) fail('La fecha no puede ser en el pasado');

    $stmt = db()->prepare(
        'INSERT INTO reservas (nombre, telefono, fecha, hora, personas, notas, estado)
         VALUES (?, ?, ?, ?, ?, ?, ?)'
    );
    $stmt->execute([
        clean($b['nombre']),
        clean($b['telefono'] ?? ''),
        $b['fecha'],
        $b['hora'],
        (int)$b['personas'],
        clean($b['notas'] ?? ''),
        'pendiente',
    ]);
    ok(['id' => db()->lastInsertId()], '¡Reserva recibida! Te contactaremos pronto.');
}

// ── GET / PUT — requieren autenticación ───────────────────────
$me = requireAuth();

// ── GET — listar reservas ─────────────────────────────────────
if ($method === 'GET') {
    $fecha  = get('fecha', '');
    $estado = get('estado', '');
    $limit  = min((int)get('limit', 50), 200);

    $where = []; $params = [];
    if ($fecha)  { $where[] = 'r.fecha = ?';   $params[] = $fecha; }
    if ($estado) { $where[] = 'r.estado = ?';  $params[] = $estado; }

    $sql = 'SELECT r.*, m.numero AS mesa_numero
            FROM reservas r
            LEFT JOIN mesas m ON m.id = r.mesa_id'
         . ($where ? ' WHERE ' . implode(' AND ', $where) : '')
         . ' ORDER BY r.fecha ASC, r.hora ASC LIMIT ' . $limit;

    $stmt = db()->prepare($sql);
    $stmt->execute($params);
    ok($stmt->fetchAll());
}

// ── PUT — cambiar estado ──────────────────────────────────────
if ($method === 'PUT') {
    requireRole('admin', 'manager');
    if (!$id) fail('ID requerido');
    $b = body();
    $fields = []; $vals = [];
    if (!empty($b['estado']))    { $fields[] = 'estado=?';    $vals[] = $b['estado']; }
    if (!empty($b['mesa_id']))   { $fields[] = 'mesa_id=?';   $vals[] = (int)$b['mesa_id']; }
    if (!empty($b['notas']))     { $fields[] = 'notas=?';     $vals[] = clean($b['notas']); }
    if (!$fields) fail('Nada que actualizar');
    $vals[] = $id;
    db()->prepare('UPDATE reservas SET ' . implode(',', $fields) . ' WHERE id=?')->execute($vals);
    ok(null, 'Reserva actualizada');
}

fail('Método no permitido', 405);
