<?php
// ============================================================
//  FÉNIX — Comentarios y ratings de mesa (sistema QR)
//  POST   /api/comentarios.php          → cliente envía rating (sin auth)
//  GET    /api/comentarios.php          → admin ve todos los comentarios (auth)
//  GET    /api/comentarios.php?resumen=1 → promedios por mesa (auth)
// ============================================================
require_once __DIR__ . '/helpers.php';
cors();

// Auto-crear tabla si no existe
db()->exec("
    CREATE TABLE IF NOT EXISTS comentarios (
        id         INT AUTO_INCREMENT PRIMARY KEY,
        mesa_id    INT          NOT NULL,
        rating     TINYINT      NOT NULL DEFAULT 5,
        comentario TEXT         NULL,
        created_at DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
        INDEX idx_mesa (mesa_id),
        INDEX idx_fecha (created_at)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
");

$method = $_SERVER['REQUEST_METHOD'];

// ── POST — cliente envía su opinión (público, sin auth) ───────
if ($method === 'POST') {
    $b = body();

    $mesaId = isset($b['mesa_id']) ? (int)$b['mesa_id'] : 0;
    if (!$mesaId) fail('mesa_id requerido');

    // Validar que la mesa exista
    $check = db()->prepare("SELECT id FROM mesas WHERE id = ? LIMIT 1");
    $check->execute([$mesaId]);
    if (!$check->fetch()) fail('Mesa no encontrada', 404);

    // Validar rating
    $rating = isset($b['rating']) ? (int)$b['rating'] : 0;
    if ($rating < 1 || $rating > 5) fail('Rating debe ser entre 1 y 5');

    // Anti-spam: max 1 comentario por mesa cada 5 minutos
    $spam = db()->prepare("
        SELECT COUNT(*) FROM comentarios
        WHERE mesa_id = ?
          AND created_at >= DATE_SUB(NOW(), INTERVAL 5 MINUTE)
    ");
    $spam->execute([$mesaId]);
    if ((int)$spam->fetchColumn() > 0) {
        fail('Ya recibimos tu opinión reciente. ¡Gracias por tu feedback!', 429);
    }

    $comentario = isset($b['comentario']) ? mb_substr(trim($b['comentario']), 0, 500) : null;

    $ins = db()->prepare("
        INSERT INTO comentarios (mesa_id, rating, comentario) VALUES (?, ?, ?)
    ");
    $ins->execute([$mesaId, $rating, $comentario ?: null]);

    ok(['id' => (int)db()->lastInsertId()], '¡Gracias por tu opinión!');
}

// ── GET — staff/admin consulta comentarios (auth) ─────────────
if ($method === 'GET') {
    requireAuth();

    $resumen = get('resumen');
    $mesaId  = (int)get('mesa_id', 0);

    // Resumen: promedio de rating por mesa
    if ($resumen) {
        $rows = db()->query("
            SELECT m.numero AS mesa_numero, m.zona,
                   ROUND(AVG(c.rating), 1) AS promedio,
                   COUNT(c.id)             AS total_comentarios,
                   MAX(c.created_at)       AS ultimo
            FROM comentarios c
            JOIN mesas m ON m.id = c.mesa_id
            GROUP BY c.mesa_id, m.numero, m.zona
            ORDER BY promedio ASC
        ")->fetchAll();
        ok($rows);
    }

    // Lista completa (con filtro opcional por mesa)
    $sql = "
        SELECT c.id, c.rating, c.comentario, c.created_at,
               m.numero AS mesa_numero, m.zona
        FROM comentarios c
        JOIN mesas m ON m.id = c.mesa_id
    ";
    $params = [];
    if ($mesaId) {
        $sql .= " WHERE c.mesa_id = :mesa_id";
        $params[':mesa_id'] = $mesaId;
    }
    $sql .= " ORDER BY c.created_at DESC LIMIT 200";

    $stmt = db()->prepare($sql);
    $stmt->execute($params);
    ok($stmt->fetchAll());
}

fail('Método no permitido', 405);
