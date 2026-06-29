<?php
// ============================================================
//  GET  /api/finanzas.php?tipo=ingresos|egresos|resumen
//  POST /api/finanzas.php?tipo=ingresos|egresos
//  PUT  /api/finanzas.php?tipo=X&id=Y
//  DELETE /api/finanzas.php?tipo=X&id=Y
// ============================================================
require_once __DIR__ . '/helpers.php';
cors();
$me     = requireAuth();
$method = $_SERVER['REQUEST_METHOD'];
$tipo   = get('tipo', 'ingresos');
$id     = (int)get('id', 0);

if ($method === 'GET') {
    if ($tipo === 'resumen') {
        $pdo = db();
        $mes = get('mes', date('Y-m'));
        [$y,$m] = explode('-', $mes);
        $ing = $pdo->prepare('SELECT COALESCE(SUM(monto),0) FROM finanzas_ingresos WHERE YEAR(fecha)=? AND MONTH(fecha)=?');
        $ing->execute([$y,$m]);
        $egr = $pdo->prepare('SELECT COALESCE(SUM(monto),0) FROM finanzas_egresos WHERE YEAR(fecha)=? AND MONTH(fecha)=?');
        $egr->execute([$y,$m]);
        $totalIng = (int)$ing->fetchColumn();
        $totalEgr = (int)$egr->fetchColumn();
        ok(['ingresos'=>$totalIng,'egresos'=>$totalEgr,'flujo'=>$totalIng-$totalEgr]);
    }

    // ── Resumen del día actual (para el KPI del dashboard) ────
    if ($tipo === 'resumen_hoy') {
        $pdo  = db();
        $hoy  = date('Y-m-d');
        $ingH = $pdo->prepare('SELECT COALESCE(SUM(monto),0) FROM finanzas_ingresos WHERE fecha=?');
        $ingH->execute([$hoy]);
        $egrH = $pdo->prepare('SELECT COALESCE(SUM(monto),0) FROM finanzas_egresos WHERE fecha=?');
        $egrH->execute([$hoy]);
        // Contar comandas cobradas hoy
        $comsH = $pdo->prepare("SELECT COUNT(*) FROM comandas WHERE DATE(created_at)=? AND estado='cobrada'");
        $comsH->execute([$hoy]);
        $totalIng = (int)$ingH->fetchColumn();
        $totalEgr = (int)$egrH->fetchColumn();
        ok([
            'ingresos_hoy'      => $totalIng,
            'egresos_hoy'       => $totalEgr,
            'flujo_hoy'         => $totalIng - $totalEgr,
            'comandas_cobradas' => (int)$comsH->fetchColumn(),
            'fecha'             => $hoy,
        ]);
    }
    if ($tipo === 'ingresos') {
        $rows = db()->query('SELECT i.*,u.nombre AS usuario_nombre FROM finanzas_ingresos i LEFT JOIN usuarios u ON u.id=i.usuario_id ORDER BY i.fecha DESC LIMIT 200')->fetchAll();
        ok($rows);
    }
    if ($tipo === 'egresos') {
        $rows = db()->query('SELECT e.*, u.nombre AS usuario_nombre FROM finanzas_egresos e LEFT JOIN usuarios u ON u.id=e.usuario_id ORDER BY e.fecha DESC LIMIT 200')->fetchAll();
        ok($rows);
    }
    fail('tipo no válido');
}

if ($method === 'POST') {
    $b = body();
    if ($tipo === 'ingresos') {
        if (empty($b['monto'])) fail('monto requerido');
        $stmt = db()->prepare('INSERT INTO finanzas_ingresos (comanda_id,fecha,categoria,descripcion,monto,metodo_pago,origen,usuario_id) VALUES (?,?,?,?,?,?,?,?)');
        $stmt->execute([
            $b['comanda_id']  ?? null,
            $b['fecha']       ?? date('Y-m-d'),
            $b['categoria']   ?? 'otros',
            clean($b['descripcion'] ?? ''),
            (int)$b['monto'],
            $b['metodo_pago'] ?? 'efectivo',
            $b['origen']      ?? 'manual',
            $me['id'],
        ]);
        ok(['id'=>db()->lastInsertId()],'Ingreso registrado');
    }
    if ($tipo === 'egresos') {
        if (empty($b['monto']) || empty($b['descripcion'])) fail('monto y descripcion requeridos');
        $stmt = db()->prepare('INSERT INTO finanzas_egresos (fecha,categoria,descripcion,proveedor,monto,metodo_pago,recurrente,estado,observaciones,usuario_id) VALUES (?,?,?,?,?,?,?,?,?,?)');
        $stmt->execute([
            $b['fecha']        ?? date('Y-m-d'),
            $b['categoria']    ?? 'otros',
            clean($b['descripcion']),
            clean($b['proveedor']    ?? ''),
            (int)$b['monto'],
            $b['metodo_pago']  ?? 'transferencia',
            (int)(bool)($b['recurrente'] ?? false),
            $b['estado']       ?? 'pendiente',
            clean($b['observaciones'] ?? ''),
            $me['id'],
        ]);
        ok(['id'=>db()->lastInsertId()],'Egreso registrado');
    }
    fail('tipo no válido');
}

if ($method === 'PUT') {
    if (!$id) fail('ID requerido');
    $b = body();
    if ($tipo === 'ingresos') {
        requireRole('admin','manager');
        $stmt = db()->prepare('UPDATE finanzas_ingresos SET fecha=?,categoria=?,descripcion=?,monto=?,metodo_pago=?,origen=? WHERE id=?');
        $stmt->execute([
            $b['fecha']       ?? date('Y-m-d'),
            $b['categoria']   ?? 'otros',
            clean($b['descripcion'] ?? ''),
            (int)($b['monto'] ?? 0),
            $b['metodo_pago'] ?? 'efectivo',
            $b['origen']      ?? 'manual',
            $id,
        ]);
        ok(null,'Ingreso actualizado');
    }
    if ($tipo === 'egresos') {
        if (empty($b['monto']) || empty($b['descripcion'])) fail('monto y descripcion requeridos');
        $stmt = db()->prepare('UPDATE finanzas_egresos SET fecha=?,categoria=?,descripcion=?,proveedor=?,monto=?,metodo_pago=?,recurrente=?,estado=?,observaciones=? WHERE id=?');
        $stmt->execute([
            $b['fecha']           ?? date('Y-m-d'),
            $b['categoria']       ?? 'otros',
            clean($b['descripcion']),
            clean($b['proveedor']     ?? ''),
            (int)$b['monto'],
            $b['metodo_pago']     ?? 'transferencia',
            (int)(bool)($b['recurrente'] ?? false),
            $b['estado']          ?? 'pendiente',
            clean($b['observaciones'] ?? ''),
            $id,
        ]);
        ok(null,'Egreso actualizado');
    }
    fail('tipo no válido');
}

if ($method === 'DELETE') {
    requireRole('admin','manager');
    if (!$id) fail('ID requerido');
    $table = $tipo === 'ingresos' ? 'finanzas_ingresos' : 'finanzas_egresos';
    db()->prepare("DELETE FROM $table WHERE id=?")->execute([$id]);
    ok(null,'Registro eliminado');
}

fail('Método no permitido',405);
