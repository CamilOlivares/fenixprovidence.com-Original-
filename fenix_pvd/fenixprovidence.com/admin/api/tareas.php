<?php
// ============================================================
//  GET    /api/tareas.php[?etapa_id=X]
//  POST   /api/tareas.php
//  PUT    /api/tareas.php?id=X
//  DELETE /api/tareas.php?id=X  (solo admin)
// ============================================================
require_once __DIR__ . '/helpers.php';
cors();
$me     = requireAuth();
$method = $_SERVER['REQUEST_METHOD'];
$id     = (int)get('id', 0);

if ($method === 'GET') {
    $etapa_id = get('etapa_id');
    $resp     = get('responsable_id');

    $categoria = get('categoria');
    $sql = 'SELECT t.*,
                   u.nombre       AS responsable_nombre,
                   e.nombre       AS etapa_nombre
            FROM tareas t
            LEFT JOIN usuarios u ON u.id = t.responsable_id
            LEFT JOIN etapas   e ON e.id = t.etapa_id
            WHERE 1=1';
    $params = [];
    if ($etapa_id !== null) { $sql .= ' AND t.etapa_id=:etapa_id';  $params[':etapa_id']  = (int)$etapa_id; }
    if ($resp)              { $sql .= ' AND t.responsable_id=:resp'; $params[':resp']       = $resp; }
    if ($categoria)         { $sql .= ' AND t.categoria=:cat';       $params[':cat']        = $categoria; }
    $sql .= ' ORDER BY t.fecha_limite ASC, t.prioridad DESC';

    $stmt = db()->prepare($sql);
    $stmt->execute($params);
    ok($stmt->fetchAll());
}

if ($method === 'POST') {
    $b = body();
    if (empty($b['descripcion'])) fail('descripcion requerida');
    $stmt = db()->prepare('INSERT INTO tareas
        (descripcion, responsable_id, etapa_id, categoria, fase, fecha_limite, prioridad, estado, observaciones, creado_por)
        VALUES (?,?,?,?,?,?,?,?,?,?)');
    $stmt->execute([
        trim($b['descripcion']),
        $b['responsable_id'] ?? null,
        $b['etapa_id']       ?? null,
        trim($b['categoria']    ?? ''),
        trim($b['fase']         ?? ''),
        $b['fecha_limite']   ?? null,
        $b['prioridad']      ?? 'media',
        $b['estado']         ?? 'pendiente',
        trim($b['observaciones'] ?? ''),
        $me['id'],
    ]);
    ok(['id' => db()->lastInsertId()], 'Tarea creada');
}

if ($method === 'PUT') {
    if (!$id) fail('ID requerido');
    $b = body();
    $allowed = ['descripcion','responsable_id','etapa_id','categoria','fase','fecha_limite','prioridad','estado','observaciones'];
    $fields=[]; $vals=[];
    foreach ($allowed as $f) {
        if (!array_key_exists($f, $b)) continue;
        $fields[] = "$f=?";
        $vals[]   = in_array($f, ['descripcion','fase','observaciones']) ? trim((string)$b[$f]) : $b[$f];
    }
    if (!$fields) fail('Nada que actualizar');
    $vals[] = $id;
    db()->prepare('UPDATE tareas SET '.implode(',',$fields).' WHERE id=?')->execute($vals);
    ok(null,'Tarea actualizada');
}

if ($method === 'DELETE') {
    requireRole('admin');
    if (!$id) fail('ID requerido');
    db()->prepare('DELETE FROM tareas WHERE id=?')->execute([$id]);
    ok(null,'Tarea eliminada');
}

fail('Método no permitido',405);
