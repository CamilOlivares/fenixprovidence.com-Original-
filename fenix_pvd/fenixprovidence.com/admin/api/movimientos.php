<?php
// ============================================================
//  FÉNIX BAR LOUNGE — Movimientos de Inventario
//  GET  /api/movimientos.php                    → últimos 100 movimientos
//  GET  /api/movimientos.php?inventario_id=X    → movimientos de un ítem
//  GET  /api/movimientos.php?recientes=N        → últimos N movimientos (dashboard)
//  GET  /api/movimientos.php?resumen=1          → estadísticas del día
//  POST /api/movimientos.php                    → registrar movimiento
// ============================================================
require_once __DIR__ . '/helpers.php';
cors();
$me     = requireAuth();
$method = $_SERVER['REQUEST_METHOD'];

// ─────────────────────────────────────────────────────────────
//  GET
// ─────────────────────────────────────────────────────────────
if ($method === 'GET') {

    $invId    = (int)get('inventario_id', 0);
    $recientes = (int)get('recientes', 0);
    $resumen  = get('resumen');
    $pdo      = db();

    // ── Resumen del día ───────────────────────────────────────
    if ($resumen) {
        $hoy = date('Y-m-d');
        $stmt = $pdo->prepare("
            SELECT
                tipo,
                COUNT(*)                     AS total_movimientos,
                SUM(cantidad)                AS total_cantidad
            FROM movimientos_inventario
            WHERE DATE(created_at) = ?
            GROUP BY tipo
        ");
        $stmt->execute([$hoy]);
        $rows = $stmt->fetchAll();
        $resultado = ['fecha' => $hoy, 'por_tipo' => []];
        foreach ($rows as $r) {
            $resultado['por_tipo'][$r['tipo']] = [
                'movimientos' => (int)$r['total_movimientos'],
                'cantidad'    => (float)$r['total_cantidad'],
            ];
        }
        ok($resultado);
    }

    // ── Últimos N movimientos (para widgets) ──────────────────
    if ($recientes > 0) {
        $limit = min($recientes, 200);
        $stmt = $pdo->prepare("
            SELECT m.*,
                   inv.nombre    AS item_nombre,
                   inv.unidad    AS item_unidad,
                   inv.categoria AS item_categoria,
                   u.nombre      AS usuario_nombre
            FROM movimientos_inventario m
            JOIN inventario inv ON inv.id = m.inventario_id
            LEFT JOIN usuarios u ON u.id = m.usuario_id
            ORDER BY m.created_at DESC
            LIMIT ?
        ");
        $stmt->execute([$limit]);
        ok($stmt->fetchAll());
    }

    // ── Movimientos de un ítem específico ─────────────────────
    if ($invId) {
        $stmt = $pdo->prepare("
            SELECT m.*,
                   u.nombre AS usuario_nombre
            FROM movimientos_inventario m
            LEFT JOIN usuarios u ON u.id = m.usuario_id
            WHERE m.inventario_id = ?
            ORDER BY m.created_at DESC
            LIMIT 50
        ");
        $stmt->execute([$invId]);
        ok($stmt->fetchAll());
    }

    // ── Todos los movimientos recientes (default: 100) ────────
    $stmt = $pdo->query("
        SELECT m.*,
               inv.nombre    AS item_nombre,
               inv.unidad    AS item_unidad,
               inv.categoria AS item_categoria,
               u.nombre      AS usuario_nombre
        FROM movimientos_inventario m
        JOIN inventario inv ON inv.id = m.inventario_id
        LEFT JOIN usuarios u ON u.id = m.usuario_id
        ORDER BY m.created_at DESC
        LIMIT 100
    ");
    ok($stmt->fetchAll());
}

// ─────────────────────────────────────────────────────────────
//  POST — Registrar un movimiento y actualizar el stock
// ─────────────────────────────────────────────────────────────
if ($method === 'POST') {
    $b          = body();
    $invId      = (int)($b['inventario_id'] ?? 0);
    $tipo       = trim($b['tipo']           ?? '');
    $cantidad   = (float)($b['cantidad']    ?? 0);
    $motivo     = trim($b['motivo']         ?? '');
    $referencia = trim($b['referencia']     ?? '');

    // Validaciones
    if (!$invId) fail('inventario_id requerido');
    if (!in_array($tipo, ['entrada','ajuste','merma','consumo'])) {
        fail('tipo debe ser: entrada, ajuste, merma o consumo');
    }
    if ($cantidad <= 0) fail('cantidad debe ser mayor a 0');

    $pdo = db();

    // Leer stock actual (con bloqueo para evitar race conditions)
    $stmt = $pdo->prepare('SELECT stock_actual, nombre FROM inventario WHERE id=? AND activo=1 FOR UPDATE');
    $pdo->beginTransaction();
    try {
        $stmt->execute([$invId]);
        $item = $stmt->fetch();
        if (!$item) {
            $pdo->rollBack();
            fail('Ítem de inventario no encontrado', 404);
        }

        $stockAntes = (float)$item['stock_actual'];

        // Calcular nuevo stock según el tipo
        switch ($tipo) {
            case 'entrada':
                // Sumar: llegó mercancía del proveedor
                $stockDespues = $stockAntes + $cantidad;
                break;
            case 'merma':
            case 'consumo':
                // Restar: pérdida, rotura, consumo personal
                $stockDespues = max(0, $stockAntes - $cantidad);
                break;
            case 'ajuste':
                // Reemplazar con el valor correcto del inventario físico
                // 'cantidad' = el stock REAL contado
                $stockDespues = $cantidad;
                // Recalcular la diferencia para el log
                $cantidad = abs($stockDespues - $stockAntes);
                break;
        }

        // Actualizar stock en inventario
        $pdo->prepare('UPDATE inventario SET stock_actual=? WHERE id=?')
            ->execute([$stockDespues, $invId]);

        // Insertar movimiento en el log
        $pdo->prepare('
            INSERT INTO movimientos_inventario
                (inventario_id, tipo, cantidad, stock_antes, stock_despues, motivo, referencia, usuario_id)
            VALUES (?,?,?,?,?,?,?,?)
        ')->execute([
            $invId,
            $tipo,
            $tipo === 'ajuste' ? abs($stockDespues - $stockAntes) : $cantidad,
            $stockAntes,
            $stockDespues,
            $motivo ?: null,
            $referencia ?: null,
            $me['id'],
        ]);

        $pdo->commit();

        ok([
            'stock_antes'   => $stockAntes,
            'stock_despues' => $stockDespues,
            'item'          => $item['nombre'],
        ], ucfirst($tipo) . ' registrado correctamente');

    } catch (\Throwable $e) {
        $pdo->rollBack();
        throw $e;
    }
}

fail('Método no permitido', 405);
