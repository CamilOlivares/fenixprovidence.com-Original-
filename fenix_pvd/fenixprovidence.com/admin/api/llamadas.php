<?php
// ============================================================
//  FÉNIX — Llamadas de mesa (sistema QR)
//
//  ROUTING INTELIGENTE:
//  · Al recibir una llamada, se detecta si la mesa tiene garzón asignado.
//  · Si lo tiene → la llamada va dirigida a ese garzón (garzon_id)
//    y tiene TIEMPO_ESCALADA segundos para atenderla antes de que
//    pase al pool general visible para todo el staff.
//  · Si no hay garzón asignado → entra directo al pool general.
//
//  POST   /api/llamadas.php          → cliente llama (sin auth)
//  GET    /api/llamadas.php          → staff ve llamadas pendientes (auth)
//  PUT    /api/llamadas.php?id=X     → marcar como atendida (auth)
// ============================================================
require_once __DIR__ . '/helpers.php';
cors();

// ── Tiempo estándar antes de escalar al pool (segundos) ──────
define('TIEMPO_ESCALADA', 180);   // 3 minutos

// ── Auto-crear / migrar tabla llamadas ───────────────────────
db()->exec("
    CREATE TABLE IF NOT EXISTS llamadas (
        id            INT AUTO_INCREMENT PRIMARY KEY,
        mesa_id       INT          NOT NULL,
        tipo          VARCHAR(40)  NOT NULL DEFAULT 'garzón',
        garzon_id     INT          NULL,          -- garzón objetivo (si la mesa tenía uno)
        escalada_at   DATETIME     NULL,          -- cuando pasa al pool general
        atendida      TINYINT(1)   NOT NULL DEFAULT 0,
        created_at    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
        atendida_at   DATETIME     NULL,
        INDEX idx_mesa  (mesa_id),
        INDEX idx_pend  (atendida, created_at)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
");

// Migrar columnas opcionales si la tabla ya existía sin ellas
foreach (['garzon_id INT NULL DEFAULT NULL', 'escalada_at DATETIME NULL DEFAULT NULL'] as $col) {
    try { db()->exec("ALTER TABLE llamadas ADD COLUMN $col"); }
    catch (PDOException $e) { /* ya existe */ }
}

$method = $_SERVER['REQUEST_METHOD'];

// ── POST — cliente solicita atención (público, sin auth) ──────
if ($method === 'POST') {
    $b = body();

    $mesaId = isset($b['mesa_id']) ? (int)$b['mesa_id'] : 0;
    if (!$mesaId) fail('mesa_id requerido');

    // Validar que la mesa exista y obtener su garzón asignado
    $mesaRow = db()->prepare("SELECT id, garzon_id FROM mesas WHERE id = ? LIMIT 1");
    $mesaRow->execute([$mesaId]);
    $mesa = $mesaRow->fetch();
    if (!$mesa) fail('Mesa no encontrada', 404);

    // Anti-spam: bloquear si ya hay una llamada sin atender en los últimos 30 s
    $spam = db()->prepare("
        SELECT COUNT(*) FROM llamadas
        WHERE mesa_id = ?
          AND atendida  = 0
          AND created_at >= DATE_SUB(NOW(), INTERVAL 30 SECOND)
    ");
    $spam->execute([$mesaId]);
    if ((int)$spam->fetchColumn() > 0) {
        fail('Tu llamada ya fue registrada. El garzón viene en camino.', 429);
    }

    $tipo = trim($b['tipo'] ?? 'garzón');
    if (!in_array($tipo, ['garzón','cuenta','agua','otro'])) $tipo = 'garzón';

    // ── Routing inteligente ──────────────────────────────────
    // Si la mesa tiene garzón asignado → dirigir la llamada a él
    // con un tiempo de TIEMPO_ESCALADA para atender antes del pool general.
    $garzonObjetivo = $mesa['garzon_id'] ?: null;
    $escaladaAt     = $garzonObjetivo
        ? date('Y-m-d H:i:s', time() + TIEMPO_ESCALADA)
        : null;

    $ins = db()->prepare("
        INSERT INTO llamadas (mesa_id, tipo, garzon_id, escalada_at)
        VALUES (?, ?, ?, ?)
    ");
    $ins->execute([$mesaId, $tipo, $garzonObjetivo, $escaladaAt]);

    $msg = $garzonObjetivo
        ? '¡Tu garzón fue notificado! Viene en camino.'
        : '¡Llamada registrada! Un garzón disponible te atenderá.';

    ok(['id' => (int)db()->lastInsertId()], $msg);
}

// ── GET — staff consulta llamadas pendientes (auth) ───────────
if ($method === 'GET') {
    $me = requireAuth();
    $yoId = (int)$me['id'];

    $soloPendientes = get('pendientes', '1');

    $sql = "
        SELECT l.id, l.tipo, l.atendida, l.created_at, l.atendida_at,
               l.garzon_id      AS garzon_objetivo_id,
               l.escalada_at,
               -- ¿Esta llamada está dirigida al usuario actual Y aún no escaló?
               CASE WHEN l.garzon_id = :yo_id
                         AND (l.escalada_at IS NULL OR NOW() < l.escalada_at)
                    THEN 1 ELSE 0 END AS para_mi,
               -- ¿Ya pasó al pool general? (sin garzón o tiempo expirado)
               CASE WHEN l.garzon_id IS NULL
                         OR (l.escalada_at IS NOT NULL AND NOW() >= l.escalada_at)
                    THEN 1 ELSE 0 END AS es_general,
               TIMESTAMPDIFF(SECOND, NOW(), l.escalada_at) AS segundos_restantes,
               m.id     AS mesa_id,
               m.numero AS mesa_numero,
               m.zona   AS mesa_zona,
               g.nombre AS garzon_nombre
        FROM llamadas l
        JOIN  mesas    m ON m.id = l.mesa_id
        LEFT  JOIN usuarios g ON g.id = l.garzon_id
    ";

    $params = [':yo_id' => $yoId];

    if ($soloPendientes !== '0') {
        // Mostrar solo llamadas relevantes para este usuario:
        //   1. Sin garzón asignado (pool general inmediato)
        //   2. Dirigidas a mí (para_mi)
        //   3. Dirigidas a otro pero que ya escalaron (timer expirado → pool general)
        // Así, durante la ventana de exclusividad, las llamadas de otro garzón
        // son INVISIBLES para el resto del staff hasta que escalen.
        $sql .= "
            WHERE l.atendida = 0
              AND (
                  l.garzon_id IS NULL
                  OR l.garzon_id = :yo_id
                  OR (l.escalada_at IS NOT NULL AND NOW() >= l.escalada_at)
              )";
    }

    $sql .= " ORDER BY para_mi DESC, l.created_at ASC";

    $stmt = db()->prepare($sql);
    $stmt->execute($params);
    $rows = $stmt->fetchAll();

    // Devolver llamadas + yo_id para que el frontend sepa quién es el usuario actual
    ok([
        'llamadas' => $rows,
        'yo_id'    => $yoId,
        'tiempo_escalada' => TIEMPO_ESCALADA,
    ]);
}

// ── PUT — marcar llamada como atendida (auth) ─────────────────
if ($method === 'PUT') {
    requireAuth();
    $id = (int)get('id', 0);
    if (!$id) fail('ID requerido');

    $upd = db()->prepare("
        UPDATE llamadas
        SET atendida = 1, atendida_at = NOW()
        WHERE id = ? AND atendida = 0
    ");
    $upd->execute([$id]);

    if ($upd->rowCount() === 0) fail('Llamada no encontrada o ya atendida', 404);
    ok(null, 'Llamada marcada como atendida');
}

fail('Método no permitido', 405);
