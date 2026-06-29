<?php
// ============================================================
//  GET    /api/etapas.php          → listar etapas (+ conteo tareas)
//  POST   /api/etapas.php          → crear etapa
//  PUT    /api/etapas.php?id=X     → actualizar etapa
//  DELETE /api/etapas.php?id=X     → eliminar (solo admin)
// ============================================================
require_once __DIR__ . '/helpers.php';
cors();
$me     = requireAuth();
$method = $_SERVER['REQUEST_METHOD'];
$id     = (int)get('id', 0);

if ($method === 'GET') {
    // Listar etapas con conteo de tareas totales/completadas
    $sql = '
        SELECT e.*,
               COUNT(t.id)                                          AS total_tareas,
               SUM(t.estado = "completada")                        AS tareas_completadas,
               SUM(t.estado IN ("pendiente","en_proceso"))         AS tareas_pendientes
        FROM etapas e
        LEFT JOIN tareas t ON t.etapa_id = e.id
        GROUP BY e.id
        ORDER BY e.orden ASC, e.id ASC';
    $rows = db()->query($sql)->fetchAll();
    // Calcular progreso real si hay tareas
    foreach ($rows as &$r) {
        $r['total_tareas']       = (int)$r['total_tareas'];
        $r['tareas_completadas'] = (int)$r['tareas_completadas'];
        $r['tareas_pendientes']  = (int)$r['tareas_pendientes'];
        $r['progreso']           = (int)$r['progreso'];
        // Si hay tareas, el progreso real se calcula; si no, usa el manual
        if ($r['total_tareas'] > 0) {
            $r['progreso_real'] = (int)round($r['tareas_completadas'] / $r['total_tareas'] * 100);
        } else {
            $r['progreso_real'] = $r['progreso'];
        }
    }
    ok($rows);
}

if ($method === 'POST') {
    $b = body();
    if (empty($b['nombre'])) fail('nombre requerido');
    $stmt = db()->prepare('INSERT INTO etapas
        (nombre, descripcion, responsable, duracion, estado, progreso, fecha_inicio, fecha_fin, orden)
        VALUES (?,?,?,?,?,?,?,?,?)');
    $stmt->execute([
        trim($b['nombre']),
        trim($b['descripcion'] ?? ''),
        trim($b['responsable']  ?? ''),
        trim($b['duracion']     ?? ''),
        $b['estado']       ?? 'pendiente',
        (int)($b['progreso']      ?? 0),
        $b['fecha_inicio'] ?: null,
        $b['fecha_fin']    ?: null,
        (int)($b['orden']          ?? 0),
    ]);
    ok(['id' => db()->lastInsertId()], 'Etapa creada');
}

if ($method === 'PUT') {
    if (!$id) fail('ID requerido');
    $b = body();
    $allowed = ['nombre','descripcion','responsable','duracion','estado','progreso','fecha_inicio','fecha_fin','orden'];
    $fields = []; $vals = [];
    foreach ($allowed as $f) {
        if (!array_key_exists($f, $b)) continue;
        $fields[] = "$f=?";
        $vals[]   = in_array($f, ['nombre','descripcion','responsable','duracion'])
                    ? trim((string)$b[$f])
                    : (in_array($f, ['progreso','orden']) ? (int)$b[$f] : ($b[$f] ?: null));
    }
    if (!$fields) fail('Nada que actualizar');
    $vals[] = $id;
    db()->prepare('UPDATE etapas SET '.implode(',',$fields).' WHERE id=?')->execute($vals);
    ok(null, 'Etapa actualizada');
}

if ($method === 'DELETE') {
    requireRole('admin');
    if (!$id) fail('ID requerido');
    // Desvincular tareas antes de eliminar
    db()->prepare('UPDATE tareas SET etapa_id=NULL WHERE etapa_id=?')->execute([$id]);
    db()->prepare('DELETE FROM etapas WHERE id=?')->execute([$id]);
    ok(null, 'Etapa eliminada');
}

fail('Método no permitido', 405);
