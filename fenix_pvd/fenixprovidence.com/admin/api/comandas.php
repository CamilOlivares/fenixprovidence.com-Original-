<?php
// ============================================================
//  FÉNIX — Comandas (órdenes de mesa)
//
//  GET    /api/comandas.php              → lista comandas (filtro ?estado=)
//  GET    /api/comandas.php?id=X         → comanda + items
//  POST   /api/comandas.php              → crear comanda con items
//         body: {action:'crear', mesa_id, mesa_label, items:[...], notas}
//  POST   /api/comandas.php?id=X         → cobrar comanda
//         body: {action:'cobrar', metodo_pago}
//  POST   /api/comandas.php?id=X         → agregar items a comanda abierta
//         body: {action:'agregar_items', items:[...]}
//  PUT    /api/comandas.php?id=X         → actualizar estado/notas
//  PUT    /api/comandas.php?scope=item&id=X → actualizar item (estado/cantidad)
//  DELETE /api/comandas.php?scope=item&id=X → cancelar item
// ============================================================
require_once __DIR__ . '/helpers.php';
cors();
$me     = requireAuth();
$method = $_SERVER['REQUEST_METHOD'];
$id     = (int)get('id', 0);
$scope  = get('scope', 'comanda');

// ── Auto-crear tablas ──────────────────────────────────────────
db()->exec("
    CREATE TABLE IF NOT EXISTS comandas (
        id           INT AUTO_INCREMENT PRIMARY KEY,
        mesa_id      INT          NULL,
        mesa_label   VARCHAR(100) NOT NULL DEFAULT '',
        mesero_id    INT          NULL,
        estado       VARCHAR(20)  NOT NULL DEFAULT 'abierta',
        notas        TEXT         NULL,
        total        DECIMAL(10,2) NOT NULL DEFAULT 0,
        metodo_pago  VARCHAR(50)  NULL,
        created_at   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
        updated_at   DATETIME     NULL ON UPDATE CURRENT_TIMESTAMP,
        INDEX idx_estado (estado),
        INDEX idx_mesa   (mesa_id),
        INDEX idx_fecha  (created_at)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
");
db()->exec("
    CREATE TABLE IF NOT EXISTS comanda_items (
        id           INT AUTO_INCREMENT PRIMARY KEY,
        comanda_id   INT          NOT NULL,
        menu_item_id INT          NULL,
        nombre       VARCHAR(200) NOT NULL,
        precio       DECIMAL(10,2) NOT NULL DEFAULT 0,
        cantidad     INT          NOT NULL DEFAULT 1,
        notas        TEXT         NULL,
        destino      VARCHAR(20)  NOT NULL DEFAULT 'cocina',
        estado       VARCHAR(20)  NOT NULL DEFAULT 'pendiente',
        created_at   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
        INDEX idx_comanda (comanda_id)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
");
// Migrar columna estado si la tabla ya existía sin ella
try { db()->exec("ALTER TABLE comanda_items ADD COLUMN estado VARCHAR(20) NOT NULL DEFAULT 'pendiente'"); }
catch (PDOException $e) { /* ya existe */ }

// ── PUT scope=item — actualizar item (estado, cantidad) ────────
if ($method === 'PUT' && $scope === 'item') {
    if (!$id) fail('ID de item requerido');
    $b = body();
    $allowed = ['estado', 'cantidad', 'notas'];
    $fields = []; $vals = [];
    foreach ($allowed as $f) {
        if (!array_key_exists($f, $b)) continue;
        $fields[] = "$f=?";
        $vals[]   = $f === 'cantidad' ? max(1, (int)$b[$f]) : clean((string)$b[$f]);
    }
    if (!$fields) fail('Nada que actualizar');
    $vals[] = $id;
    db()->prepare('UPDATE comanda_items SET ' . implode(',', $fields) . ' WHERE id=?')->execute($vals);
    ok(null, 'Item actualizado');
}

// ── DELETE scope=item — cancelar item ─────────────────────────
if ($method === 'DELETE' && $scope === 'item') {
    if (!$id) fail('ID de item requerido');
    db()->prepare("UPDATE comanda_items SET estado='cancelado' WHERE id=?")->execute([$id]);
    ok(null, 'Item cancelado');
}

// ── GET ────────────────────────────────────────────────────────
if ($method === 'GET') {
    if ($id) {
        // Detalle de una comanda con sus items
        $stmt = db()->prepare("
            SELECT c.*, m.numero AS mesa_numero, u.nombre AS mesero_nombre
            FROM comandas c
            LEFT JOIN mesas    m ON m.id = c.mesa_id
            LEFT JOIN usuarios u ON u.id = c.mesero_id
            WHERE c.id = ?
        ");
        $stmt->execute([$id]);
        $com = $stmt->fetch();
        if (!$com) fail('Comanda no encontrada', 404);

        $stmt2 = db()->prepare("
            SELECT ci.*, mi.imagen
            FROM comanda_items ci
            LEFT JOIN menu_items mi ON mi.id = ci.menu_item_id
            WHERE ci.comanda_id = ?
            ORDER BY ci.created_at ASC
        ");
        $stmt2->execute([$id]);
        ok(['comanda' => $com, 'items' => $stmt2->fetchAll()]);
    }

    // Lista de comandas
    $estado = get('estado');
    $sql = "
        SELECT c.*, m.numero AS mesa_numero, u.nombre AS mesero_nombre,
               (SELECT COALESCE(SUM(ci.precio * ci.cantidad), 0)
                FROM comanda_items ci
                WHERE ci.comanda_id = c.id AND ci.estado != 'cancelado') AS subtotal_calculado,
               (SELECT COUNT(*) FROM comanda_items ci WHERE ci.comanda_id = c.id AND ci.estado != 'cancelado') AS cnt_items
        FROM comandas c
        LEFT JOIN mesas    m ON m.id = c.mesa_id
        LEFT JOIN usuarios u ON u.id = c.mesero_id
        WHERE 1=1
    ";
    $params = [];
    if ($estado) {
        $sql .= ' AND c.estado = :est';
        $params[':est'] = $estado;
    }
    $sql .= ' ORDER BY c.created_at DESC LIMIT 100';
    $stmt = db()->prepare($sql);
    $stmt->execute($params);
    ok($stmt->fetchAll());
}

// ── POST ────────────────────────────────────────────────────────
if ($method === 'POST') {
    $b = body();
    $action = $b['action'] ?? 'crear';

    // ── Crear nueva comanda ────────────────────────────────────
    if ($action === 'crear') {
        if (empty($b['mesa_label'])) fail('mesa_label requerido');

        $stmt = db()->prepare("
            INSERT INTO comandas (mesa_id, mesa_label, mesero_id, notas)
            VALUES (?, ?, ?, ?)
        ");
        $stmt->execute([
            $b['mesa_id'] ?? null,
            clean($b['mesa_label']),
            $me['id'],
            clean($b['notas'] ?? ''),
        ]);
        $cid = (int)db()->lastInsertId();

        if (!empty($b['items'])) {
            $ins = db()->prepare("
                INSERT INTO comanda_items (comanda_id, menu_item_id, nombre, precio, cantidad, notas, destino)
                VALUES (?, ?, ?, ?, ?, ?, ?)
            ");
            foreach ($b['items'] as $it) {
                $ins->execute([
                    $cid,
                    $it['menu_item_id'] ?? null,
                    clean($it['nombre'] ?? ''),
                    (float)($it['precio'] ?? 0),
                    max(1, (int)($it['cantidad'] ?? 1)),
                    clean($it['notas'] ?? ''),
                    in_array($it['destino'] ?? '', ['cocina', 'barra']) ? $it['destino'] : 'cocina',
                ]);
            }
        }

        // Actualizar total en la comanda
        $tot = db()->prepare("
            SELECT COALESCE(SUM(precio * cantidad), 0)
            FROM comanda_items WHERE comanda_id = ? AND estado != 'cancelado'
        ");
        $tot->execute([$cid]);
        db()->prepare("UPDATE comandas SET total = ? WHERE id = ?")->execute([$tot->fetchColumn(), $cid]);

        ok(['id' => $cid], 'Comanda creada');
    }

    // ── Agregar items a comanda existente ──────────────────────
    if ($action === 'agregar_items') {
        if (!$id) fail('ID de comanda requerido');
        if (empty($b['items'])) fail('items requerido');

        // Verificar que la comanda esté abierta
        $check = db()->prepare("SELECT estado FROM comandas WHERE id = ?");
        $check->execute([$id]);
        $com = $check->fetch();
        if (!$com) fail('Comanda no encontrada', 404);
        if ($com['estado'] !== 'abierta') fail('La comanda ya no está abierta');

        $ins = db()->prepare("
            INSERT INTO comanda_items (comanda_id, menu_item_id, nombre, precio, cantidad, notas, destino)
            VALUES (?, ?, ?, ?, ?, ?, ?)
        ");
        foreach ($b['items'] as $it) {
            $ins->execute([
                $id,
                $it['menu_item_id'] ?? null,
                clean($it['nombre'] ?? ''),
                (float)($it['precio'] ?? 0),
                max(1, (int)($it['cantidad'] ?? 1)),
                clean($it['notas'] ?? ''),
                in_array($it['destino'] ?? '', ['cocina', 'barra']) ? $it['destino'] : 'cocina',
            ]);
        }

        // Recalcular total
        $tot = db()->prepare("
            SELECT COALESCE(SUM(precio * cantidad), 0)
            FROM comanda_items WHERE comanda_id = ? AND estado != 'cancelado'
        ");
        $tot->execute([$id]);
        db()->prepare("UPDATE comandas SET total = ? WHERE id = ?")->execute([$tot->fetchColumn(), $id]);

        ok(null, 'Items agregados a la comanda');
    }

    // ── Cobrar comanda ─────────────────────────────────────────
    if ($action === 'cobrar') {
        if (!$id) fail('ID requerido');
        $stmt = db()->prepare("SELECT * FROM comandas WHERE id = ?");
        $stmt->execute([$id]);
        $com = $stmt->fetch();
        if (!$com) fail('Comanda no encontrada', 404);
        if ($com['estado'] === 'cobrada') fail('La comanda ya fue cobrada');

        // Calcular total real (sin items cancelados)
        $tot = db()->prepare("
            SELECT COALESCE(SUM(precio * cantidad), 0)
            FROM comanda_items WHERE comanda_id = ? AND estado != 'cancelado'
        ");
        $tot->execute([$id]);
        $monto = (float)$tot->fetchColumn();

        $metodo = clean($b['metodo_pago'] ?? 'efectivo');
        db()->prepare("
            UPDATE comandas SET estado='cobrada', metodo_pago=?, total=? WHERE id=?
        ")->execute([$metodo, $monto, $id]);

        // Marcar todos los items activos como entregados
        db()->prepare("
            UPDATE comanda_items SET estado='entregado'
            WHERE comanda_id = ? AND estado NOT IN ('cancelado','entregado')
        ")->execute([$id]);

        // Registrar en finanzas si la tabla existe
        try {
            $ing = db()->prepare("
                INSERT INTO finanzas_ingresos
                    (comanda_id, fecha, categoria, descripcion, monto, metodo_pago, origen, usuario_id)
                VALUES (?, ?, ?, ?, ?, ?, ?, ?)
            ");
            $ing->execute([
                $id,
                date('Y-m-d'),
                'ventas_bebidas',
                'Mesa ' . $com['mesa_label'],
                $monto,
                $metodo,
                'comanda',
                $me['id'],
            ]);
        } catch (PDOException $e) { /* tabla de finanzas no disponible aún */ }

        ok(['total' => $monto], 'Comanda cobrada. Total: $' . number_format($monto, 0, ',', '.'));
    }

    fail('Acción no válida');
}

// ── PUT — actualizar estado/notas de comanda ───────────────────
if ($method === 'PUT') {
    if (!$id) fail('ID requerido');
    $b = body();
    $allowed = ['estado', 'notas', 'mesa_id', 'mesa_label'];
    $fields = []; $vals = [];
    foreach ($allowed as $f) {
        if (array_key_exists($f, $b)) {
            $fields[] = "$f=?";
            $vals[]   = $f === 'mesa_id' ? (int)$b[$f] : clean((string)$b[$f]);
        }
    }
    if (!$fields) fail('Nada que actualizar');
    $vals[] = $id;
    db()->prepare('UPDATE comandas SET ' . implode(',', $fields) . ' WHERE id=?')->execute($vals);
    ok(null, 'Comanda actualizada');
}

fail('Método no permitido', 405);
